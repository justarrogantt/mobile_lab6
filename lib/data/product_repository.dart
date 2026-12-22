import 'product.dart';
import 'product_api_client.dart';

class ProductRepository {
  ProductRepository(this._api);

  final ProductApiClient _api;

  Future<List<Product>> loadProducts() async {
    final items = await _api.fetchProducts();
    return List.unmodifiable(
      items.map((item) => Product.fromJson(item as Map<String, dynamic>)),
    );
  }
}
