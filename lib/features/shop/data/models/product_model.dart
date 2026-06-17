import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.image,
    required this.price,
    this.variationId,
  });

  /// Parses product JSON from the Aesthetic ERP API.
  /// Supports both flat format and nested `product` format from cart responses.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // The API may return `name` instead of `title`
    final title =
        (json['name'] as String?)?.trim() ??
        (json['title'] as String?)?.trim() ??
        '';

    // Price can be under various keys depending on the API endpoint
    final price =
        _parseDouble(json['selling_price']) ??
        _parseDouble(json['unit_price']) ??
        _parseDouble(json['min_price_excluding_tax']) ??
        _parseDouble(json['max_price_excluding_tax']) ??
        _parseDouble(json['price']) ??
        0;

    // Image can be under `image_url`, `image`, or `product_image`
    final imageRaw =
        (json['image_url'] as String?)?.trim() ??
        (json['product_image'] as String?)?.trim() ??
        (json['image'] as String?)?.trim() ??
        '';
    final image = _normalizeImageUrl(imageRaw);

    // Category can be under `category` (object or string) or `category_name`
    String category = 'General';
    final rawCat = json['category'];
    if (rawCat is Map<String, dynamic>) {
      category = (rawCat['name'] as String?)?.trim() ?? 'General';
    } else if (rawCat is String) {
      category = rawCat.trim().isEmpty ? 'General' : rawCat.trim();
    } else if (json['category_name'] is String) {
      category = (json['category_name'] as String?)?.trim() ?? 'General';
    }

    return ProductModel(
      id:
          (json['id'] as num?)?.toInt() ??
          (json['product_id'] as num?)?.toInt() ??
          0,
      title: title,
      description:
          (json['product_description'] as String?)?.trim() ??
          (json['description'] as String?)?.trim() ??
          '',
      category: category,
      image: image,
      price: price,
      variationId: (json['variation_id'] as num?)?.toInt(),
    );
  }

  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static String _normalizeImageUrl(String url) {
    final u = url.trim();
    if (u.isEmpty) return '';
    // The ERP frequently returns a generic placeholder which fails to load on web
    // (and spams the console). Treat it as "no image".
    final lower = u.toLowerCase();
    if (lower.endsWith('/img/default.png') || lower.contains('img/default.png')) {
      return '';
    }
    return u;
  }

  final int id;
  final String title;
  final String description;
  final String category;
  final String image;
  final double price;
  final int? variationId;

  String get shortTitle {
    if (title.length <= 38) return title;
    return '${title.substring(0, 35)}...';
  }

  String get displayCategory {
    if (category.isEmpty) return 'General';
    return category
        .split(RegExp(r"[\\s_'-]+"))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }

  bool get isService {
    final cat = category.toLowerCase().trim();
    return cat == 'service' || cat == 'services';
  }

  bool get isProduct {
    final cat = category.toLowerCase().trim();
    return cat == 'product' || cat == 'products';
  }

  bool get showPrice => !isService;

  int get discountPercent => 5 + (id % 4);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'image': image,
        'price': price,
        'variation_id': variationId,
      };

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    category,
    image,
    price,
    variationId,
  ];
}
