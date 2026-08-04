import '../../../../core/utils/network_image_url.dart';

class UpcomingAppointmentDoctor {
  const UpcomingAppointmentDoctor({
    required this.id,
    required this.name,
    required this.mobile,
    required this.imageUrl,
  });

  final int id;
  final String name;
  final String mobile;
  final String imageUrl;

  factory UpcomingAppointmentDoctor.fromJson(Map<String, dynamic> json) {
    return UpcomingAppointmentDoctor(
      id: UpcomingAppointmentModel._parseInt(json['id']),
      name: (json['name'] as String?)?.trim() ?? '',
      mobile: json['mobile']?.toString().trim() ?? '',
      imageUrl: normalizeNetworkImageUrl(
        (json['image'] as String?) ?? (json['image_url'] as String?),
      ),
    );
  }
}

class UpcomingAppointmentModel {
  const UpcomingAppointmentModel({
    required this.bookingId,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.date,
    required this.startTime,
    required this.datetime,
    required this.duration,
    required this.status,
    required this.statusText,
    required this.cost,
    required this.clinicId,
    this.doctor,
    this.bookingType = '',
    this.consultType = '',
    this.paymentMode = '',
  });

  final int bookingId;
  final String patientId;
  final String patientName;
  final int doctorId;
  final UpcomingAppointmentDoctor? doctor;
  final String date;
  final String startTime;
  final String datetime;
  final int duration;
  final int status;
  final String statusText;
  final String bookingType;
  final String consultType;
  final double cost;
  final int clinicId;
  final String paymentMode;

  String get doctorName {
    final name = doctor?.name.trim() ?? '';
    if (name.isNotEmpty) return name;
    return doctorId > 0 ? 'Doctor #$doctorId' : 'Doctor';
  }

  String get displayTitle {
    if (consultType.trim().isNotEmpty) return consultType.trim();
    if (bookingType.trim().isNotEmpty) return bookingType.trim();
    return 'Appointment';
  }

  String get statusLabel {
    if (statusText.trim().isNotEmpty) return statusText.trim();
    return 'Scheduled';
  }

  DateTime? get startsAt {
    final raw = datetime.trim().isNotEmpty ? datetime.trim() : '$date $startTime';
    if (raw.trim().isEmpty) return null;
    try {
      final normalized = raw.contains('T') ? raw : raw.replaceFirst(' ', 'T');
      return DateTime.tryParse(normalized)?.toLocal();
    } catch (_) {
      return null;
    }
  }

  String get formattedDate {
    final start = startsAt;
    if (start == null) return date;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[start.month - 1]} ${start.day}, ${start.year}';
  }

  String get formattedTime {
    final start = startsAt;
    if (start == null) {
      final t = startTime.trim();
      if (t.length >= 5) return t.substring(0, 5);
      return t;
    }
    final hour = start.hour;
    final minute = start.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  factory UpcomingAppointmentModel.fromJson(Map<String, dynamic> json) {
    final rawDoctor = json['doctor'];
    return UpcomingAppointmentModel(
      bookingId: _parseInt(json['booking_id'] ?? json['id']),
      patientId: json['patient_id']?.toString() ?? '',
      patientName: (json['patient_name'] as String?)?.trim() ?? '',
      doctorId: _parseInt(json['doctor_id']),
      doctor: rawDoctor is Map
          ? UpcomingAppointmentDoctor.fromJson(
              Map<String, dynamic>.from(rawDoctor),
            )
          : null,
      date: json['date']?.toString() ??
          json['appointment_date']?.toString() ??
          '',
      startTime: json['start_time']?.toString() ??
          json['slot_time']?.toString() ??
          '',
      datetime: json['datetime']?.toString() ?? '',
      duration: _parseInt(json['duration']),
      status: _parseInt(json['status']),
      statusText: (json['status_text'] as String?)?.trim() ??
          (json['status_name'] as String?)?.trim() ??
          '',
      bookingType: json['booking_type']?.toString().trim() ?? '',
      consultType: json['consult_type']?.toString().trim() ?? '',
      cost: _parseDouble(json['cost']),
      clinicId: _parseInt(json['clinic_id']),
      paymentMode: json['payment_mode']?.toString().trim() ?? '',
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
