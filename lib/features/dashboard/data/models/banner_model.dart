import '../../../../core/utils/network_image_url.dart';

class BannerModel {
  const BannerModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.linkUrl,
    required this.sortOrder,
  });

  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String linkUrl;
  final int sortOrder;

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: _parseInt(json['id']),
      title: (json['title'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      imageUrl: normalizeNetworkImageUrl(
        (json['image_url'] as String?) ?? (json['image'] as String?),
      ),
      linkUrl: (json['link_url'] as String?)?.trim() ?? '',
      sortOrder: _parseInt(json['sort_order']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is num) return value.toInt();
    return 0;
  }
}
