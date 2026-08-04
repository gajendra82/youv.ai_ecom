import 'package:equatable/equatable.dart';

import '../../../../core/utils/network_image_url.dart';

class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.image,
    required this.price,
    this.variationId,
    this.brand = '',
    this.sku = '',
    this.unit = '',
    this.descriptionHtml = '',
    this.images = const [],
    this.tags = const [],
  });

  /// Parses product/service JSON from the Aesthetic ERP API.
  /// Supports both flat format and nested `product` format from cart responses.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final title =
        (json['name'] as String?)?.trim() ??
        (json['title'] as String?)?.trim() ??
        '';

    final price =
        _parseDouble(json['selling_price']) ??
        _parseDouble(json['unit_price']) ??
        _parseDouble(json['min_price_inc_tax']) ??
        _parseDouble(json['min_price']) ??
        _parseDouble(json['min_price_excluding_tax']) ??
        _parseDouble(json['max_price_excluding_tax']) ??
        _parseDouble(json['price']) ??
        0;

    final imageRaw =
        (json['image_url'] as String?)?.trim() ??
        (json['product_image'] as String?)?.trim() ??
        (json['image'] as String?)?.trim() ??
        '';
    final image = _normalizeImageUrl(imageRaw);

    String category = '';
    final rawCat = json['category'];
    if (rawCat is Map) {
      category = (rawCat['name'] as String?)?.trim() ?? '';
    } else if (rawCat is String) {
      category = rawCat.trim();
    } else if (json['category_name'] is String) {
      category = (json['category_name'] as String?)?.trim() ?? '';
    }

    final html = (json['description'] as String?)?.trim() ??
        (json['product_description'] as String?)?.trim() ??
        '';
    final plain = (json['description_plain'] as String?)?.trim() ?? '';
    final description =
        plain.isNotEmpty ? plain : _stripHtml(html);

    int? variationId = (json['variation_id'] as num?)?.toInt();
    if (variationId == null) {
      final variations = json['variations'];
      if (variations is List && variations.isNotEmpty) {
        final first = variations.first;
        if (first is Map) {
          variationId = (first['variation_id'] as num?)?.toInt();
        }
      }
    }

    final images = _parseImages(json, fallback: image);
    final tags = _parseTags(json);

    return ProductModel(
      id:
          (json['id'] as num?)?.toInt() ??
          (json['product_id'] as num?)?.toInt() ??
          0,
      title: title,
      description: description,
      descriptionHtml: html,
      category: category,
      image: image,
      images: images,
      tags: tags,
      price: price,
      variationId: variationId,
      brand: () {
        final b = json['brand'];
        if (b is String) return b.trim();
        if (b is Map) return (b['name'] as String?)?.trim() ?? '';
        return (json['brand_name'] as String?)?.trim() ?? '';
      }(),
      sku: json['sku']?.toString().trim() ?? '',
      unit: () {
        final u = json['unit'];
        if (u is String) return u.trim();
        if (u is Map) {
          return (u['actual_name'] as String?)?.trim() ??
              (u['short_name'] as String?)?.trim() ??
              (u['name'] as String?)?.trim() ??
              '';
        }
        return '';
      }(),
    );
  }

  static List<String> _parseImages(
    Map<String, dynamic> json, {
    required String fallback,
  }) {
    final collected = <String>[];

    void addUrl(dynamic value) {
      if (value is String) {
        final n = _normalizeImageUrl(value);
        if (n.isNotEmpty && !collected.contains(n)) collected.add(n);
      } else if (value is Map) {
        final url = value['url'] ??
            value['image_url'] ??
            value['image'] ??
            value['src'];
        addUrl(url);
      }
    }

    for (final key in [
      'images',
      'media',
      'gallery',
      'product_images',
      'image_urls',
    ]) {
      final raw = json[key];
      if (raw is List) {
        for (final item in raw) {
          addUrl(item);
        }
      }
    }

    addUrl(json['image_url']);
    addUrl(json['product_image']);
    addUrl(json['image']);

    if (collected.isEmpty && fallback.isNotEmpty) {
      collected.add(fallback);
    }
    return List.unmodifiable(collected);
  }

  static List<String> _parseTags(Map<String, dynamic> json) {
    final collected = <String>[];

    void addTag(dynamic value) {
      if (value == null) return;
      if (value is String) {
        for (final part in value.split(RegExp(r'[,|/]'))) {
          final tag = part.trim();
          if (tag.isNotEmpty && !collected.contains(tag)) {
            collected.add(tag);
          }
        }
        return;
      }
      if (value is List) {
        for (final item in value) {
          addTag(item);
        }
        return;
      }
      if (value is Map) {
        addTag(value['name'] ?? value['title'] ?? value['label'] ?? value['tag']);
      }
    }

    addTag(json['tags']);
    addTag(json['tag']);
    addTag(json['product_tags']);
    addTag(json['labels']);

    return List.unmodifiable(collected);
  }

  static String _stripHtml(String input) {
    if (input.isEmpty) return '';
    return input
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  static double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static String _normalizeImageUrl(String url) {
    return normalizeNetworkImageUrl(url);
  }

  final int id;
  final String title;
  final String description;
  final String descriptionHtml;
  final String category;
  final String image;
  final List<String> images;
  final List<String> tags;
  final double price;
  final int? variationId;
  final String brand;
  final String sku;
  final String unit;

  List<String> get galleryImages =>
      images.isNotEmpty ? images : (image.isEmpty ? const [] : [image]);

  String get shortTitle {
    if (title.length <= 38) return title;
    return '${title.substring(0, 35)}...';
  }

  String get displayCategory {
    if (category.isEmpty) return '';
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
        'images': images,
        'tags': tags,
        'price': price,
        'variation_id': variationId,
        'brand': brand,
        'sku': sku,
        'unit': unit,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        descriptionHtml,
        category,
        image,
        images,
        tags,
        price,
        variationId,
        brand,
        sku,
        unit,
      ];
}
