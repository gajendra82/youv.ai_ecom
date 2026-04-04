import '../../../shop/data/models/product_model.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> fetchProducts();
}

class HttpProductRepository implements ProductRepository {
  HttpProductRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final json = await apiClient.get(ApiConstants.products);

    if (json['success'] == false) {
      throw ProductApiException(
        (json['msg'] as String?) ?? 'Failed to load products',
      );
    }

    // API may return products under `data` key or directly as a list
    final rawProducts = json['data'];
    if (rawProducts is! List) {
      throw const ProductApiException('Unexpected API response format.');
    }

    return rawProducts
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
