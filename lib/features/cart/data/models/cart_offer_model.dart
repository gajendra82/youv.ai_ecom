import 'package:equatable/equatable.dart';

class CartOfferModel extends Equatable {
  const CartOfferModel({
    required this.id,
    required this.title,
    this.discountType = '',
    this.discountValue = 0,
    this.estimatedDiscount = 0,
    this.isApplied = false,
  });

  final int id;
  final String title;
  final String discountType;
  final double discountValue;
  final double estimatedDiscount;
  final bool isApplied;

  bool get isPercentage => discountType.toLowerCase().trim() == 'percentage';

  String get discountLabel {
    if (discountValue <= 0 && estimatedDiscount <= 0) return '';
    if (isPercentage && discountValue > 0) {
      return '${discountValue.toStringAsFixed(0)}% OFF';
    }
    if (estimatedDiscount > 0) {
      return 'Save ₹${estimatedDiscount.toStringAsFixed(0)}';
    }
    if (discountValue > 0) {
      return 'Flat ₹${discountValue.toStringAsFixed(0)} OFF';
    }
    return '';
  }

  factory CartOfferModel.fromJson(Map<String, dynamic> json) {
    return CartOfferModel(
      id: _parseInt(json['id']),
      title: (json['title'] as String?)?.trim() ??
          (json['name'] as String?)?.trim() ??
          'Offer',
      discountType: (json['discount_type'] as String?)?.trim() ?? '',
      discountValue: _parseDouble(json['discount_value']),
      estimatedDiscount: _parseDouble(
        json['estimated_discount'] ?? json['discount_amount'],
      ),
      isApplied: json['is_applied'] == true ||
          json['is_applied'] == 1 ||
          json['is_applied']?.toString() == '1',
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

  @override
  List<Object?> get props => [
        id,
        title,
        discountType,
        discountValue,
        estimatedDiscount,
        isApplied,
      ];
}
