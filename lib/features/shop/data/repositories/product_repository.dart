import '../../../shop/data/models/product_model.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

abstract class ProductRepository {
  Future<List<ProductModel>> fetchProducts();
  Future<List<ProductModel>> fetchServices();
}

class HttpProductRepository implements ProductRepository {
  HttpProductRepository({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    return _fetchList(ApiConstants.products, 'products');
  }

  @override
  Future<List<ProductModel>> fetchServices() async {
    return _fetchList(ApiConstants.services, 'services');
  }

  Future<List<ProductModel>> _fetchList(String path, String label) async {
    final json = await apiClient.get(path);

    if (json['success'] == false) {
      throw ProductApiException(
        (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Failed to load $label',
      );
    }

    final raw = json['data'];
    if (raw is! List) {
      throw ProductApiException('Unexpected $label API response format.');
    }

    return raw
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }
}

class ProductApiException implements Exception {
  const ProductApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
