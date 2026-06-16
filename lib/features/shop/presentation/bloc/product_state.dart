part of 'product_bloc.dart';

enum ProductStatus { initial, loading, success, failure }

final class ProductState extends Equatable {
  const ProductState({
    required this.status,
    required this.allProducts,
    required this.visibleProducts,
    required this.categories,
    required this.selectedCategory,
    required this.searchQuery,
    required this.displayLimit,
    required this.totalMatching,
    required this.hasMore,
    required this.isLoadingMore,
    required this.errorMessage,
  });

  const ProductState.initial()
    : status = ProductStatus.initial,
      allProducts = const [],
      visibleProducts = const [],
      categories = const ['All'],
      selectedCategory = 'All',
      searchQuery = '',
      displayLimit = ProductBloc.pageSize,
      totalMatching = 0,
      hasMore = false,
      isLoadingMore = false,
      errorMessage = null;

  final ProductStatus status;
  final List<ProductModel> allProducts;
  final List<ProductModel> visibleProducts;
  final List<String> categories;
  final String selectedCategory;
  final String searchQuery;
  final int displayLimit;
  final int totalMatching;
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;

  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? allProducts,
    List<ProductModel>? visibleProducts,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    int? displayLimit,
    int? totalMatching,
    bool? hasMore,
    bool? isLoadingMore,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      visibleProducts: visibleProducts ?? this.visibleProducts,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      displayLimit: displayLimit ?? this.displayLimit,
      totalMatching: totalMatching ?? this.totalMatching,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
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
        searchQuery,
        displayLimit,
        totalMatching,
        hasMore,
        isLoadingMore,
        errorMessage,
      ];
}
