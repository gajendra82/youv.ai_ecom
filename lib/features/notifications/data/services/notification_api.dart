import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationApi {
  NotificationApi(this._apiClient);

  final ApiClient _apiClient;

  static const _path = ApiConstants.notifications;

  Future<void> _ensureBearerToken() async {
    final token = await _apiClient.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('[NotificationAPI] missing Bearer token');
      throw const ApiException(
        'Not authenticated. Please log in again.',
        statusCode: 401,
      );
    }
    final preview = token.length <= 8
        ? '****'
        : '${token.substring(0, 4)}…${token.substring(token.length - 4)}';
    debugPrint('[NotificationAPI] Bearer token attached ($preview)');
  }

  /// GET /api/app/notifications
  Future<List<NotificationModel>> getNotifications() async {
    final url = '${ApiConstants.baseUrl}$_path';
    debugPrint('[NotificationAPI] GET $url');

    try {
      await _ensureBearerToken();
      final json = await _apiClient.get(_path, auth: true);
      debugPrint('[NotificationAPI] response: $json');

      if (json['success'] == false) {
        debugPrint(
          '[NotificationAPI] failed: ${json['message'] ?? json['msg']}',
        );
        return const [];
      }

      final raw = json['data'];
      List list;
      if (raw is List) {
        list = raw;
      } else if (raw is Map && raw['notifications'] is List) {
        list = raw['notifications'] as List;
      } else {
        list = const [];
      }

      final items = list
          .whereType<Map>()
          .map(
            (e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(growable: false);

      debugPrint('[NotificationAPI] loaded ${items.length}');
      return items;
    } on ApiException catch (e) {
      debugPrint(
        '[NotificationAPI] HTTP ${e.statusCode ?? '?'} failed: ${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('[NotificationAPI] error: $e');
      rethrow;
    }
  }
}
