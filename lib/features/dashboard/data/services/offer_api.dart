import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/offer_model.dart';

class OfferApi {
  OfferApi(this._apiClient);

  final ApiClient _apiClient;

  static const _path = ApiConstants.offers;
  static const _dashboardPath = ApiConstants.dashboardOffers;

  Future<List<OfferModel>> getOffers() => _fetch(_path, label: 'offers');

  Future<List<OfferModel>> getDashboardOffers() =>
      _fetch(_dashboardPath, label: 'dashboard-offers');

  Future<List<OfferModel>> _fetch(String path, {required String label}) async {
    final url = '${ApiConstants.baseUrl}$path';
    debugPrint('[OfferAPI] GET $url');

    try {
      final json = await _apiClient.get(path);

      if (json['success'] == false) {
        debugPrint('[OfferAPI] $label failed: ${json['message'] ?? json['msg']}');
        return const [];
      }

      final raw = json['data'];
      if (raw is! List || raw.isEmpty) return const [];

      final offers = raw
          .whereType<Map>()
          .map((e) => OfferModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);

      offers.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      debugPrint('[OfferAPI] $label loaded ${offers.length}');
      return offers;
    } catch (e) {
      debugPrint('[OfferAPI] $label error: $e');
      return const [];
    }
  }
}
