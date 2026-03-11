import 'package:equatable/equatable.dart';

class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.image,
    required this.price,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? 'General',
      image: (json['image'] as String?)?.trim() ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
    );
  }

  final int id;
  final String title;
  final String description;
  final String category;
  final String image;
  final double price;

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

  int get discountPercent => 5 + (id % 4);

  @override
  List<Object?> get props => [id, title, description, category, image, price];
}
