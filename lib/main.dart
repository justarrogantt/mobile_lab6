import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'bloc/catalog_bloc.dart';
import 'bloc/favorites_cubit.dart';
import 'data/product_api_client.dart';
import 'data/product_repository.dart';
import 'screens/catalog_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(ProductApp(preferences: preferences));
}

class ProductApp extends StatelessWidget {
  const ProductApp({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => http.Client(),
      dispose: (client) => client.close(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => CatalogBloc(
              ProductRepository(ProductApiClient(context.read<http.Client>())),
            )..add(const CatalogRequested()),
          ),
          BlocProvider(create: (_) => FavoritesCubit(preferences)),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Справочник продуктов',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF226454),
            ),
          ),
          home: const CatalogScreen(),
        ),
      ),
    );
  }
}
