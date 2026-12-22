import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ProductApiClient {
  ProductApiClient(this._client);

  final http.Client _client;

  Future<List<dynamic>> fetchProducts() async {
    final uri = Uri.https('dummyjson.com', '/products', {
      'limit': '0',
      'select': 'id,title,description,category,price,rating,thumbnail,images',
    });
    if (kDebugMode) debugPrint('GET $uri');

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (kDebugMode) debugPrint('GET /products → ${response.statusCode}');
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }

    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! Map<String, dynamic> || json['products'] is! List) {
      throw const FormatException('В ответе API отсутствует массив products');
    }
    return json['products'] as List<dynamic>;
  }
}
