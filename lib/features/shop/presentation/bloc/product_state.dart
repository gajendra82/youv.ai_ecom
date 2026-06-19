part of 'product_bloc.dart';

enum ProductStatus { initial, loading, success, failure }

final class ProductState extends Equatable {
  const ProductState({
    required this.status,
    required this.allProducts,
    required this.allServices,
    required this.visibleProducts,
    required this.visibleServices,
    required this.categories,
    required this.selectedCategory,
    required this.searchQuery,
    required this.displayLimit,
    required this.servicesDisplayLimit,
    required this.totalMatching,
    required this.hasMore,
    required this.hasMoreServices,
    required this.isLoadingMore,
    required this.isLoadingMoreServices,
    required this.errorMessage,
  });

  const ProductState.initial()
    : status = ProductStatus.initial,
      allProducts = const [],
      allServices = const [],
      visibleProducts = const [],
      visibleServices = const [],
      categories = const ['All'],
      selectedCategory = 'All',
      searchQuery = '',
      displayLimit = ProductBloc.pageSize,
      servicesDisplayLimit = ProductBloc.servicesPageSize,
      totalMatching = 0,
      hasMore = false,
      hasMoreServices = false,
      isLoadingMore = false,
      isLoadingMoreServices = false,
      errorMessage = null;

  final ProductStatus status;
  final List<ProductModel> allProducts;
  final List<ProductModel> allServices;
  final List<ProductModel> visibleProducts;
  final List<ProductModel> visibleServices;
  final List<String> categories;
  final String selectedCategory;
  final String searchQuery;
  final int displayLimit;
  final int servicesDisplayLimit;
  final int totalMatching;
  final bool hasMore;
  final bool hasMoreServices;
  final bool isLoadingMore;
  final bool isLoadingMoreServices;
  final String? errorMessage;

  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? allProducts,
    List<ProductModel>? allServices,
    List<ProductModel>? visibleProducts,
    List<ProductModel>? visibleServices,
    List<String>? categories,
    String? selectedCategory,
    String? searchQuery,
    int? displayLimit,
    int? servicesDisplayLimit,
    int? totalMatching,
    bool? hasMore,
    bool? hasMoreServices,
    bool? isLoadingMore,
    bool? isLoadingMoreServices,
    String? errorMessage,
  }) {
    return ProductState(
      status: status ?? this.status,
      allProducts: allProducts ?? this.allProducts,
      allServices: allServices ?? this.allServices,
      visibleProducts: visibleProducts ?? this.visibleProducts,
      visibleServices: visibleServices ?? this.visibleServices,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      displayLimit: displayLimit ?? this.displayLimit,
      servicesDisplayLimit:
          servicesDisplayLimit ?? this.servicesDisplayLimit,
      totalMatching: totalMatching ?? this.totalMatching,
      hasMore: hasMore ?? this.hasMore,
      hasMoreServices: hasMoreServices ?? this.hasMoreServices,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isLoadingMoreServices:
          isLoadingMoreServices ?? this.isLoadingMoreServices,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allProducts,
        allServices,
        visibleProducts,
        visibleServices,
        categories,
        selectedCategory,
        searchQuery,
        displayLimit,
        servicesDisplayLimit,
        totalMatching,
        hasMore,
        hasMoreServices,
        isLoadingMore,
        isLoadingMoreServices,
        errorMessage,
      ];
}
