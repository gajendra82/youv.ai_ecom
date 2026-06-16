class DoctorModel {
  DoctorModel({
    required this.id,
    required this.name,
    required this.role,
    this.specialization = '',
    this.imageUrl = '',
    this.establishmentId = 0,
  });

  final int id;
  final String name;
  /// Normalised lowercase role: 'doctor' | 'therapist' | other
  final String role;
  final String specialization;
  final String imageUrl;
  final int establishmentId;

  bool get isDoctor => role == 'doctor';
  bool get isTherapist => role == 'therapist';

  /// Parse one staff object from the role-keyed API response.
  /// [roleKey] is the key from the `staff` map, e.g. "Doctor", "Therapist".
  factory DoctorModel.fromStaffJson(
    Map<String, dynamic> json,
    String roleKey,
  ) {
    final name = json['staff_name'] as String? ??
        json['name'] as String? ??
        '${json['first_name'] ?? ''} ${json['last_name'] ?? ''}'.trim();

    // Pick establishmentId from the first staff_location if present
    int estId = 0;
    final locs = json['staff_locations'];
    if (locs is List && locs.isNotEmpty) {
      final first = locs.first;
      if (first is Map<String, dynamic>) {
        estId = _parseInt(first['user_map_id']) != 0
            ? _parseInt(first['user_map_id'])
            : _parseInt(first['clinic_id']);
      }
    }

    return DoctorModel(
      id: _parseInt(json['id']),
      name: name.isEmpty ? 'Unknown' : name,
      role: roleKey.toLowerCase().trim(),
      specialization: json['specialization'] as String? ??
          json['department'] as String? ??
          '',
      imageUrl: _normalizeImageUrl(
        (json['profile_image'] as String?) ??
            (json['image'] as String?) ??
            '',
      ),
      establishmentId: estId,
    );
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static String _normalizeImageUrl(String url) {
    final u = url.trim();
    if (u.isEmpty) return '';
    final lower = u.toLowerCase();
    if (lower.endsWith('/img/default.png') || lower.contains('img/default.png')) {
      return '';
    }
    return u;
  }
}
