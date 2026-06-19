class AddressModel {
  const AddressModel({
    this.id,
    required this.label,
    required this.addressLine1,
    this.addressLine2 = '',
    required this.city,
    required this.state,
    this.country = 'India',
    required this.zipCode,
    this.addressType = 'both',
    this.isDefault = false,
    this.name = '',
    this.phone = '',
  });

  final int? id;
  final String label;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final String addressType;
  final bool isDefault;
  final String name;
  final String phone;

  String get line1 => addressLine1;
  String get pincode => zipCode;

  String get formattedSingleLine {
    final parts = <String>[
      addressLine1,
      if (addressLine2.isNotEmpty) addressLine2,
      '$city, $state $zipCode',
      country,
    ];
    return parts.where((p) => p.trim().isNotEmpty).join(', ');
  }

  Map<String, dynamic> toCreateJson() => {
        'label': label,
        'address_line_1': addressLine1,
        if (addressLine2.isNotEmpty) 'address_line_2': addressLine2,
        'city': city,
        'state': state,
        'country': country,
        'zip_code': zipCode,
        'address_type': addressType,
        'is_default': isDefault,
      };

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: _parseInt(json['id']),
      label: json['label'] as String? ?? '',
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
      addressType: json['address_type'] as String? ?? 'both',
      isDefault: json['is_default'] == true || json['is_default'] == 1,
      name: json['name'] as String? ??
          json['full_name'] as String? ??
          '',
      phone: json['phone'] as String? ??
          json['mobile'] as String? ??
          '',
    );
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }
}
