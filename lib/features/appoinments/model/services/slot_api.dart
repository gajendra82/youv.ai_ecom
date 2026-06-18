import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../slot_model.dart';

class SlotApi {
  SlotApi(this._apiClient);

  final ApiClient _apiClient;

  /// POST astheticBaseUrl/api/v3/patient/appointments/available-slots
  ///
  /// Response shape:
  /// { status, message, data: { ..., slots: [ {slot,end,tag,count}, ... ] } }
  Future<List<SlotModel>> getSlots({
    required int patientId,
    required int docexaUserMapId,
    required int clinicId,
    required int serviceId,
    required int doctorId,
    required DateTime date,
    String? slotTime,
  }) async {
    final body = <String, dynamic>{
      'patient_id': patientId,
      'docexa_user_map_id': docexaUserMapId,
      'clinic_id': clinicId,
      'service_id': serviceId,
      'doctor_id': doctorId,
      'appointment_date': _formatDate(date),
      if (slotTime != null && slotTime.trim().isNotEmpty) 'slot_time': slotTime,
    };

    final response = await _apiClient.postAt(
      ApiConstants.astheticBaseUrl,
      ApiConstants.availableSlotsV2,
      body: body,
      auth: true,
    );

    final data = response['data'];
    final raw =
        (data is Map<String, dynamic> && data['slots'] is List) ? data['slots'] as List : const <dynamic>[];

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
