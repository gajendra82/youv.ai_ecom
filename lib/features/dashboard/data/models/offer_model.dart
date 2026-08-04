import '../../../../core/utils/network_image_url.dart';

class OfferProductModel {
  const OfferProductModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
  });

  final int id;
  final String name;
  final String imageUrl;
  final String category;

  factory OfferProductModel.fromJson(Map<String, dynamic> json) {
    return OfferProductModel(
      id: OfferModel._parseInt(json['id']),
      name: (json['name'] as String?)?.trim() ?? '',
      imageUrl: normalizeNetworkImageUrl(
        (json['image_url'] as String?) ?? (json['image'] as String?),
      ),
      category: (json['category'] as String?)?.trim() ?? '',
    );
  }
}

class OfferModel {
  const OfferModel({
    required this.id,
    required this.offerType,
    required this.title,
    required this.description,
    required this.category,
    required this.couponCode,
    required this.discountType,
    required this.discountValue,
    required this.minOrderAmount,
    required this.maxDiscountAmount,
    required this.imageUrl,
    required this.linkUrl,
    required this.startsAt,
    required this.endsAt,
    required this.sortOrder,
    this.showOnDashboard = false,
    this.product,
  });

  final int id;
  final String offerType;
  final String title;
  final String description;
  final String category;
  final String couponCode;
  final String discountType;
  final double discountValue;
  final double minOrderAmount;
  final double maxDiscountAmount;
  final String imageUrl;
  final String linkUrl;
  final String startsAt;
  final String endsAt;
  final int sortOrder;
  final bool showOnDashboard;
  final OfferProductModel? product;

  bool get isPercentage => discountType.toLowerCase().trim() == 'percentage';

  String get discountLabel {
    if (discountValue <= 0) return '';
    if (isPercentage) return '${discountValue.toStringAsFixed(0)}% OFF';
    return 'Flat ₹${discountValue.toStringAsFixed(0)} OFF';
  }

  String get validityLabel {
    if (startsAt.trim().isEmpty && endsAt.trim().isEmpty) return '';
    if (startsAt.trim().isEmpty) return 'Valid till ${_formatDate(endsAt)}';
    if (endsAt.trim().isEmpty) return 'Starts ${_formatDate(startsAt)}';
    return '${_formatDate(startsAt)} - ${_formatDate(endsAt)}';
  }

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    return OfferModel(
      id: _parseInt(json['id']),
      offerType: (json['offer_type'] as String?)?.trim() ?? '',
      title: (json['title'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ??
          (rawProduct is Map
              ? ((rawProduct['category'] as String?)?.trim() ?? '')
              : ''),
      couponCode: (json['coupon_code'] as String?)?.trim() ?? '',
      discountType: (json['discount_type'] as String?)?.trim() ?? '',
      discountValue: _parseDouble(json['discount_value']),
      minOrderAmount: _parseDouble(json['min_order_amount']),
      maxDiscountAmount: _parseDouble(json['max_discount_amount']),
      imageUrl: normalizeNetworkImageUrl(
        (json['image_url'] as String?) ?? (json['image'] as String?),
      ),
      linkUrl: (json['link_url'] as String?)?.trim() ?? '',
      startsAt: json['starts_at']?.toString() ?? '',
      endsAt: json['ends_at']?.toString() ?? '',
      sortOrder: _parseInt(json['sort_order']),
      showOnDashboard: json['show_on_dashboard'] == true ||
          json['show_on_dashboard'] == 1 ||
          json['show_on_dashboard']?.toString() == '1',
      product: rawProduct is Map<String, dynamic>
          ? OfferProductModel.fromJson(rawProduct)
          : rawProduct is Map
              ? OfferProductModel.fromJson(Map<String, dynamic>.from(rawProduct))
              : null,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static String _formatDate(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return '';
    try {
      final dt = DateTime.tryParse(value)?.toLocal();
      if (dt == null) return value;
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return value;
    }
  }
}
