import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/upcoming_appointment_model.dart';

class UpcomingAppointmentApi {
  UpcomingAppointmentApi(this._apiClient);

  final ApiClient _apiClient;

  static const _path = ApiConstants.upcomingAppointments;

  Future<void> _ensureBearerToken() async {
    final token = await _apiClient.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('[UpcomingAppointmentsAPI] missing Bearer token');
      throw const ApiException(
        'Not authenticated. Please log in again.',
        statusCode: 401,
      );
    }
    final preview = token.length <= 8
        ? '****'
        : '${token.substring(0, 4)}…${token.substring(token.length - 4)}';
    debugPrint('[UpcomingAppointmentsAPI] Bearer token attached ($preview)');
  }

  /// GET /api/app/appointments/upcoming
  /// Sends the saved auth token as `Authorization: Bearer <token>`.
  Future<List<UpcomingAppointmentModel>> getUpcoming() async {
    final url = '${ApiConstants.baseUrl}$_path';
    debugPrint('[UpcomingAppointmentsAPI] GET $url');

    try {
      await _ensureBearerToken();
      final json = await _apiClient.get(_path, auth: true);
      debugPrint('[UpcomingAppointmentsAPI] response: $json');

      if (json['success'] == false) {
        debugPrint(
          '[UpcomingAppointmentsAPI] failed: ${json['message'] ?? json['msg']}',
        );
        return const [];
      }

      final raw = json['data'];
      if (raw is! List || raw.isEmpty) return const [];

      final items = raw
          .whereType<Map>()
          .map(
            (e) => UpcomingAppointmentModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(growable: false);

      items.sort((a, b) {
        final aStart = a.startsAt;
        final bStart = b.startsAt;
        if (aStart == null && bStart == null) return 0;
        if (aStart == null) return 1;
        if (bStart == null) return -1;
        return aStart.compareTo(bStart);
      });

      debugPrint('[UpcomingAppointmentsAPI] loaded ${items.length}');
      return items;
    } on ApiException catch (e) {
      debugPrint(
        '[UpcomingAppointmentsAPI] HTTP ${e.statusCode ?? '?'} failed: ${e.message}',
      );
      return const [];
    } catch (e) {
      debugPrint('[UpcomingAppointmentsAPI] error: $e');
      return const [];
    }
  }
}
