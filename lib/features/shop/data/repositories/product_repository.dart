import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_model.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> fetchProducts();
}

class HttpProductRepository implements ProductRepository {
  HttpProductRepository({required this.client, required this.baseUrl});

  final http.Client client;
  final String baseUrl;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final uri = Uri.parse('$baseUrl/products');
    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw ProductApiException(
        'Failed to load products (${response.statusCode})',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const ProductApiException('Unexpected API response format.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(ProductModel.fromJson)
        .toList(growable: false);
  }
}

class ProductApiException implements Exception {
  const ProductApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
