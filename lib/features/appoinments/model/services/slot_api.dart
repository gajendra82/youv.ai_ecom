import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../slot_model.dart';

class SlotApi {
  SlotApi(this._apiClient);

  final ApiClient _apiClient;

  /// GET {baseurl2}/api/v3/getAvaliableSlotsByRooms/{estId}/{doctorId}/{roomId}/{date}
  Future<List<SlotModel>> getSlots({
    required int establishmentId,
    required int doctorId,
    required int roomId,
    required DateTime date,
  }) async {
    final dateStr = _formatDate(date);
    final path =
        '${ApiConstants.availableSlots}/$establishmentId/$doctorId/$roomId/$dateStr';

    final response = await _apiClient.getAt(
      ApiConstants.baseurl2,
      path,
      auth: true,
    );

    final data = response['data'];
    final List<dynamic> raw;

    if (data is List) {
      raw = data;
    } else if (data is Map<String, dynamic> && data['slots'] is List) {
      raw = data['slots'] as List<dynamic>;
    } else {
      raw = [];
    }

    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;

    return raw
        .whereType<Map<String, dynamic>>()
        .map(SlotModel.fromJson)
        .where((s) {
          if (!isToday) return true;
          final parsed = _parseSlotTime(s.time, now);
          return parsed == null || parsed.isAfter(now);
        })
        .toList();
  }

  /// yyyy-MM-dd without intl dependency
  static String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Parse "09:00 AM" / "14:30" style slot times into a DateTime on [ref] day.
  static DateTime? _parseSlotTime(String time, DateTime ref) {
    try {
      final t = time.trim().toUpperCase();
      final isPm = t.endsWith('PM');
      final isAm = t.endsWith('AM');
      final clean = t.replaceAll('AM', '').replaceAll('PM', '').trim();
      final parts = clean.split(':');
      int hour = int.parse(parts[0]);
      final int minute = parts.length > 1 ? int.parse(parts[1]) : 0;
      if (isPm && hour != 12) hour += 12;
      if (isAm && hour == 12) hour = 0;
      return DateTime(ref.year, ref.month, ref.day, hour, minute);
    } catch (_) {
      return null;
    }
  }
}
