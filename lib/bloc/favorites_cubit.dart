import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesCubit extends Cubit<Set<int>> {
  FavoritesCubit(this._preferences)
    : super(
        Set.unmodifiable(
          (_preferences.getStringList(_key) ?? [])
              .map(int.tryParse)
              .whereType<int>(),
        ),
      );

  static const _key = 'favorite_product_ids';
  final SharedPreferences _preferences;
  Future<void> _save = Future.value();

  void toggle(int id) {
    final ids = {...state};
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    emit(Set.unmodifiable(ids));

    _save = _save.then((_) async {
      try {
        final saved = await _preferences.setStringList(
          _key,
          ids.map((id) => id.toString()).toList(),
        );
        if (!saved && kDebugMode) debugPrint('Не удалось сохранить избранное');
      } catch (error) {
        if (kDebugMode) debugPrint('Ошибка сохранения избранного: $error');
      }
    });
  }

  @override
  Future<void> close() async {
    await _save;
    await super.close();
  }
}
