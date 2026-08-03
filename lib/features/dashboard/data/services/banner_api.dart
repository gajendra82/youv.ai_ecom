import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/banner_model.dart';

class BannerApi {
  BannerApi(this._apiClient);

  final ApiClient _apiClient;

  static const _path = ApiConstants.banners;

  /// GET /api/app/banners
  Future<List<BannerModel>> getBanners() async {
    final url = '${ApiConstants.baseUrl}$_path';
    debugPrint('[BannerAPI] GET $url');

    try {
      final json = await _apiClient.get(_path);
      debugPrint('[BannerAPI] response: $json');

      if (json['success'] == false) {
        debugPrint(
          '[BannerAPI] failed: ${json['message'] ?? json['msg']}',
        );
        return const [];
      }

      final raw = json['data'];
      if (raw is! List || raw.isEmpty) {
        debugPrint('[BannerAPI] empty banners');
        return const [];
      }

      final banners = raw
          .whereType<Map>()
          .map((e) => BannerModel.fromJson(Map<String, dynamic>.from(e)))
          .where((b) => b.imageUrl.isNotEmpty)
          .toList(growable: false);

      banners.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      debugPrint('[BannerAPI] loaded ${banners.length} banner(s)');
      return banners;
    } catch (e) {
      debugPrint('[BannerAPI] error: $e');
      return const [];
    }
  }
}
