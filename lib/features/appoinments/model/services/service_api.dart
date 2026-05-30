import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../service_model.dart';

class ServiceApi {
  ServiceApi(this._apiClient);

  final ApiClient _apiClient;

  /// GET api/servicesPackages/{docexaUserMapId}/{patientId}
  Future<List<ServiceModel>> getServices({
    required int docexaUserMapId,
    required String patientId,
  }) async {
    final response = await _apiClient.getAt(
      ApiConstants.baseurl2,
      '/servicesPackages/$docexaUserMapId/$patientId',
      auth: true,
    );

    final data = response['data'];
    List<dynamic> raw;
    if (data is Map<String, dynamic> && data['services'] is List) {
      raw = data['services'] as List<dynamic>;
    } else if (data is List) {
      raw = data;
    } else {
      raw = [];
    }

    return raw
        .whereType<Map<String, dynamic>>()
        .map(ServiceModel.fromJson)
        .toList();
  }
}
