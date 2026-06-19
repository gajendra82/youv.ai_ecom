import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/loyalty_points_model.dart';

class LoyaltyApi {
  LoyaltyApi(this._apiClient);

  final ApiClient _apiClient;

  /// GET astheticBaseUrl/api/loyalty/points/{patientId}
  Future<LoyaltyPointsModel> getLoyaltyPoints(String patientId) async {
    final path = '${ApiConstants.loyaltyPoints}/$patientId';
    final url = '${ApiConstants.astheticBaseUrl}$path';

    debugPrint('[LoyaltyAPI] GET $url');

    try {
      final result = await _apiClient.getAtWithMeta(
        ApiConstants.astheticBaseUrl,
        path,
      );

      debugPrint(
        '[LoyaltyAPI] HTTP ${result.statusCode} url=${result.url}',
      );

      final json = result.body;
      if (json['success'] == false) {
        final message = (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Failed to load loyalty points';
        debugPrint('[LoyaltyAPI] error response: $message');
        throw Exception(message);
      }

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        debugPrint('[LoyaltyAPI] unexpected data format: $data');
        throw Exception('Invalid loyalty response');
      }

      final points = LoyaltyPointsModel.fromJson(data);
      debugPrint(
        '[LoyaltyAPI] success: available=${points.availablePoints}, '
        'total=${points.totalPoints}, '
        'transactions=${points.recentTransactions.length}',
      );
      return points;
    } on ApiException catch (e) {
      debugPrint(
        '[LoyaltyAPI] HTTP ${e.statusCode ?? '?'} failed: ${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('[LoyaltyAPI] unexpected error: $e');
      rethrow;
    }
  }
}
