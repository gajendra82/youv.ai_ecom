class ServiceModel {
  ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.duration,
    this.category = '',
  });

  final int id;
  final String name;
  final String description;
  final String price;
  final int duration;
  /// Concern / category the service belongs to (e.g. "Skin Care", "Hair").
  /// Populated from `category`, `concern`, `service_type`, or `service_category`
  /// keys in the API response.
  final String category;

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'] as String? ??
        json['concern'] as String? ??
        json['service_type'] as String? ??
        json['service_category'] as String? ??
        json['type'] as String? ??
        '';

    return ServiceModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['base_price']?.toString() ?? '0',
      duration: json['est_duration_min'] ?? 0,
      category: rawCategory.trim(),
    );
  }
}
