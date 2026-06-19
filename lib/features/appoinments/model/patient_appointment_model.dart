class PatientAppointmentService {
  const PatientAppointmentService({required this.id, required this.name});

  final int id;
  final String name;

  factory PatientAppointmentService.fromJson(Map<String, dynamic> json) {
    return PatientAppointmentService(
      id: _parseInt(json['id']),
      name: json['name'] as String? ?? '',
    );
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}

class PatientAppointmentModel {
  PatientAppointmentModel({
    required this.bookingId,
    required this.bookingIdMd5,
    required this.patientId,
    required this.docexaUserMapId,
    required this.doctorId,
    required this.roomId,
    required this.roomName,
    required this.appointmentDate,
    required this.slotTime,
    required this.serviceIds,
    required this.services,
    required this.notes,
    required this.status,
    required this.statusName,
  });

  final int bookingId;
  final String bookingIdMd5;
  final int patientId;
  final int docexaUserMapId;
  final int doctorId;
  final int roomId;
  final String roomName;
  final String appointmentDate;
  final String slotTime;
  final List<int> serviceIds;
  final List<PatientAppointmentService> services;
  final String notes;
  final int status;
  final String statusName;

  String get primaryServiceName =>
      services.isNotEmpty ? services.first.name : 'Consultation';

  String get servicesLabel => services.map((s) => s.name).join(', ');

  DateTime? get startsAt {
    try {
      final dateParts = appointmentDate.split('-');
      if (dateParts.length != 3) return null;
      final year = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final day = int.parse(dateParts[2]);

      final time = slotTime.trim();
      final isPm = time.toUpperCase().endsWith('PM');
      final isAm = time.toUpperCase().endsWith('AM');
      final clean = time
          .toUpperCase()
          .replaceAll('AM', '')
          .replaceAll('PM', '')
          .trim();
      final timeParts = clean.split(':');
      var hour = int.parse(timeParts[0]);
      final minute = timeParts.length > 1 ? int.parse(timeParts[1]) : 0;
      if (isPm && hour != 12) hour += 12;
      if (isAm && hour == 12) hour = 0;

      return DateTime(year, month, day, hour, minute);
    } catch (_) {
      return null;
    }
  }

  bool get isUpcoming {
    final start = startsAt;
    if (start == null) return true;
    return !start.isBefore(DateTime.now());
  }

  String get formattedDate {
    final start = startsAt;
    if (start == null) return appointmentDate;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[start.month - 1]} ${start.day}, ${start.year}';
  }

  String get formattedTime {
    final start = startsAt;
    if (start == null) return slotTime;
    final hour = start.hour;
    final minute = start.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  factory PatientAppointmentModel.fromJson(Map<String, dynamic> json) {
    final rawServices = json['services'];
    final services = rawServices is List
        ? rawServices
            .whereType<Map<String, dynamic>>()
            .map(PatientAppointmentService.fromJson)
            .toList()
        : <PatientAppointmentService>[];

    final rawServiceIds = json['service_ids'];
    final serviceIds = rawServiceIds is List
        ? rawServiceIds.map(_parseInt).where((id) => id > 0).toList()
        : <int>[];

    return PatientAppointmentModel(
      bookingId: _parseInt(json['booking_id']),
      bookingIdMd5: json['bookingidmd5'] as String? ?? '',
      patientId: _parseInt(json['patient_id']),
      docexaUserMapId: _parseInt(json['docexa_user_map_id']),
      doctorId: _parseInt(json['doctor_id']),
      roomId: _parseInt(json['room_id']),
      roomName: json['room_name'] as String? ?? '',
      appointmentDate: json['appointment_date'] as String? ?? '',
      slotTime: json['slot_time'] as String? ?? '',
      serviceIds: serviceIds,
      services: services,
      notes: json['notes'] as String? ?? '',
      status: _parseInt(json['status']),
      statusName: json['status_name'] as String? ?? '',
    );
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}
