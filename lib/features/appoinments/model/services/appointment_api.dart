import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

class AppointmentApi {
  AppointmentApi(this._apiClient);

  final ApiClient _apiClient;

  /// POST {baseurl2}/appointment/createnew
  Future<String?> createAppointment({
    required String patientId,
    required int docexaUserMapId,
    required int serviceId,
    required int doctorId,
    required int roomId,
    required String slotTime,
    required String date,
    String? notes,
  }) async {
    final body = <String, dynamic>{
      'patient_id': patientId,
      'docexa_user_map_id': docexaUserMapId,
      'service_id': serviceId,
      'doctor_id': doctorId,
      'room_id': roomId,
      'slot_time': slotTime,
      'appointment_date': date,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    final response = await _apiClient.postAt(
      ApiConstants.baseurl2,
      ApiConstants.createAppointment,
      body: body,
      auth: true,
    );

    final success = response['success'] == true ||
        response['status'] == true ||
        response['message']?.toString().toLowerCase().contains('success') == true;

    if (!success) {
      return (response['message'] as String?) ??
          (response['msg'] as String?) ??
          'Failed to book appointment';
    }
    return null;
  }
}
