class AddressModel {
  const AddressModel({
    this.id,
    required this.label,
    required this.name,
    required this.mobile,
    required this.addressLine1,
    this.addressLine2 = '',
    required this.city,
    required this.state,
    this.country = 'India',
    required this.zipCode,
    this.landmark = '',
    this.isDefault = false,
  });

  final int? id;
  final String label;
  final String name;
  final String mobile;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final String landmark;
  final bool isDefault;

  /// Back-compat aliases used by checkout / payment.
  String get phone => mobile;
  String get line1 => addressLine1;
  String get pincode => zipCode;

  String get formattedSingleLine {
    final parts = <String>[
      addressLine1,
      if (addressLine2.isNotEmpty) addressLine2,
      if (landmark.isNotEmpty) landmark,
      '$city, $state $zipCode',
      country,
    ];
    return parts.where((p) => p.trim().isNotEmpty).join(', ');
  }

  /// POST body for `/app/address`.
  Map<String, dynamic> toCreateJson() => {
        'label': label.toLowerCase(),
        'name': name,
        'mobile': mobile,
        'address_line_1': addressLine1,
        'address_line_2': addressLine2,
        'city': city,
        'state': state,
        'country': country,
        'zip_code': zipCode,
        'landmark': landmark,
        'is_default': isDefault,
      };

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: _parseInt(json['id']),
      label: (json['label'] as String? ?? '').trim(),
      name: (json['name'] as String? ??
              json['full_name'] as String? ??
              '')
          .trim(),
      mobile: (json['mobile'] as String? ??
              json['phone'] as String? ??
              '')
          .toString()
          .trim(),
      addressLine1: json['address_line_1'] as String? ??
          json['line1'] as String? ??
          '',
      addressLine2: json['address_line_2'] as String? ??
          json['line2'] as String? ??
          '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      country: json['country'] as String? ?? 'India',
      zipCode: json['zip_code']?.toString() ??
          json['pincode']?.toString() ??
          json['zip']?.toString() ??
          '',
      landmark: json['landmark'] as String? ?? '',
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}
