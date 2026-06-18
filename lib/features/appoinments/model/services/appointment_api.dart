import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../patient_appointment_model.dart';

class PatientAppointmentsResult {
  const PatientAppointmentsResult({
    required this.appointments,
    this.currentPage = 1,
    this.perPage = 10,
    this.total = 0,
  });

  final List<PatientAppointmentModel> appointments;
  final int currentPage;
  final int perPage;
  final int total;
}

class AppointmentApi {
  AppointmentApi(this._apiClient);

  final ApiClient _apiClient;

  /// POST {baseurl2}/appointment/createnew
  Future<String?> createAppointment({
    required String patientId,
    required int docexaUserMapId,
    required List<int> serviceIds,
    required int doctorId,
    required int roomId,
    required String slotTime,
    required String date,
    String? notes,
  }) async {
    final body = <String, dynamic>{
      'patient_id': patientId,
      'docexa_user_map_id': docexaUserMapId,
      'service_ids': serviceIds,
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

  /// GET astheticBaseUrl/api/v3/patient/appointments/{patientId}
  Future<PatientAppointmentsResult> getPatientAppointments({
    required String patientId,
    int page = 1,
  }) async {
    final path =
        '${ApiConstants.patientAppointments}/$patientId?page=$page';
    final url = '${ApiConstants.astheticBaseUrl}$path';

    debugPrint('[AppointmentsAPI] GET $url');
    debugPrint('[AppointmentsAPI] patientId=$patientId page=$page');

    try {
      final result = await _apiClient.getAtWithMeta(
        ApiConstants.astheticBaseUrl,
        path,
        auth: true,
      );

      debugPrint(
        '[AppointmentsAPI] HTTP ${result.statusCode} url=${result.url}',
      );

      final response = result.body;
      final ok = response['status'] == 'success' ||
          response['success'] == true ||
          response['status'] == true;

      if (!ok) {
        final message =
            response['message'] as String? ?? 'Failed to load appointments';
        debugPrint('[AppointmentsAPI] error response: $message');
        throw Exception(message);
      }

      final raw = response['data'];
      final appointments = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(PatientAppointmentModel.fromJson)
              .toList()
          : <PatientAppointmentModel>[];

      debugPrint(
        '[AppointmentsAPI] success: ${appointments.length} appointment(s) received',
      );
      debugPrint('[AppointmentsAPI] message: ${response['message']}');

      final pagination = response['pagination'];
      if (pagination is Map<String, dynamic>) {
        return PatientAppointmentsResult(
          appointments: appointments,
          currentPage: _parseInt(pagination['current_page'], fallback: page),
          perPage: _parseInt(pagination['per_page'], fallback: 10),
          total: _parseInt(pagination['total']),
        );
      }

      return PatientAppointmentsResult(appointments: appointments);
    } on ApiException catch (e) {
      debugPrint(
        '[AppointmentsAPI] HTTP ${e.statusCode ?? '?'} failed: ${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('[AppointmentsAPI] unexpected error: $e');
      rethrow;
    }
  }

  static int _parseInt(dynamic v, {int fallback = 0}) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }
}
