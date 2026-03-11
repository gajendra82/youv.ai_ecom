part of 'product_bloc.dart';

enum ProductStatus { initial, loading, success, failure }

final class ProductState extends Equatable {
  const ProductState({
    required this.status,
    required this.allProducts,
    required this.visibleProducts,
    required this.categories,
    required this.selectedCategory,
    required this.errorMessage,
  });

  const ProductState.initial()
    : status = ProductStatus.initial,
      allProducts = const [],
      visibleProducts = const [],
      categories = const ['All'],
      selectedCategory = 'All',
      errorMessage = null;

  final ProductStatus status;
  final List<ProductModel> allProducts;
  final List<ProductModel> visibleProducts;
  final List<String> categories;
  final String selectedCategory;
  final String? errorMessage;

  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? allProducts,
    List<ProductModel>? visibleProducts,
    List<String>? categories,
    String? selectedCategory,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      visibleProducts: visibleProducts ?? this.visibleProducts,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    allProducts,
    visibleProducts,
    categories,
    selectedCategory,
    errorMessage,
  ];
}
