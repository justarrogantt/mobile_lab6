import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab6/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Поиск, категория, сортировка, детали и избранное', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final preferences = await SharedPreferences.getInstance();
    final client = MockClient(
      (_) async => _response([
        _item(1, 'Green Apple', 'fruit', 7),
        _item(2, 'Red Apple', 'fruit', 3),
        _item(3, 'Carrot', 'vegetables', 2),
      ]),
    );
    await _openApp(tester, preferences, client);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fruit'));
    await tester.pumpAndSettle();
    expect(find.text('Найдено: 2'), findsOneWidget);
    expect(find.text('Carrot'), findsNothing);

    await tester.tap(find.byTooltip('Сортировка'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сначала дешёвые'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Red Apple')).dy,
      lessThan(tester.getTopLeft(find.text('Green Apple')).dy),
    );

    await tester.enterText(find.byType(TextField), '  GREEN ');
    await tester.pumpAndSettle();
    expect(find.text('Green Apple'), findsOneWidget);
    expect(find.text('Red Apple'), findsNothing);

    tester.view.physicalSize = const Size(320, 480);
    tester.view.viewInsets = const FakeViewPadding(bottom: 230);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Green Apple'));
    await tester.pumpAndSettle();
    expect(find.text('Описание'), findsOneWidget);
    expect(find.text('Описание Green Apple'), findsOneWidget);

    await tester.tap(find.byTooltip('В избранное'));
    await tester.pumpAndSettle();
    expect(preferences.getStringList('favorite_product_ids'), ['1']);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Избранное'));
    await tester.pumpAndSettle();
    expect(find.text('Green Apple'), findsOneWidget);
    await tester.tap(find.byTooltip('Убрать из избранного'));
    await tester.pumpAndSettle();
    expect(find.text('В избранном пока нет товаров'), findsOneWidget);

    await tester.tap(find.text('Каталог'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Товары не найдены'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ошибка сети, повторная загрузка и прокрутка большого списка', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final firstRequest = Completer<http.Response>();
    var requests = 0;
    final client = MockClient((request) async {
      expect(request.url.queryParameters['limit'], '0');
      requests++;
      if (requests == 1) return firstRequest.future;
      return _response([
        for (var index = 1; index <= 200; index++)
          _item(index, 'Product $index', 'fruit', index),
      ]);
    });

    await _openApp(tester, preferences, client);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    firstRequest.completeError(http.ClientException('Нет подключения'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Не удалось загрузить товары'), findsOneWidget);

    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.text('Найдено: 200'), findsOneWidget);
    expect(find.text('Product 200'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Product 200'),
      1800,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Product 200'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _openApp(
  WidgetTester tester,
  SharedPreferences preferences,
  MockClient client,
) {
  return http.runWithClient(
    () => tester.pumpWidget(ProductApp(preferences: preferences)),
    () => client,
  );
}

Map<String, Object> _item(int id, String title, String category, int price) => {
  'id': id,
  'title': title,
  'category': category,
  'price': price,
  'rating': 4.5,
  'description': 'Описание $title',
  'thumbnail': 'https://example.com/product.png',
  'images': ['https://example.com/product.png'],
};

http.Response _response(List<Map<String, Object>> items) => http.Response(
  jsonEncode({'products': items}),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
