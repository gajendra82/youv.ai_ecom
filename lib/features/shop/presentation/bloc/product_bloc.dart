import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc(this._repository) : super(const ProductState.initial()) {
    on<ProductsRequested>(_onProductsRequested);
    on<ProductCategoryChanged>(_onProductCategoryChanged);
    on<ProductSearchChanged>(_onProductSearchChanged);
    on<ProductLoadMore>(_onProductLoadMore);
    on<ProductServicesLoadMore>(_onServicesLoadMore);
  }

  static const int pageSize = 8;
  static const int servicesPageSize = 4;

  final ProductRepository _repository;

  Future<void> _onProductsRequested(
    ProductsRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(status: ProductStatus.loading, errorMessage: null));
    try {
      final productsFuture = _repository.fetchProducts();
      final servicesFuture = _repository.fetchServices().catchError(
        (_) => <ProductModel>[],
      );

      final catalog = await productsFuture;
      final services = await servicesFuture;

      final products =
          catalog.where((p) => !p.isService).toList(growable: false);
      final categories = _extractCategories(products);
      final next = state.copyWith(
        status: ProductStatus.success,
        allProducts: products,
        allServices: services,
        categories: categories,
        selectedCategory: 'All',
        searchQuery: '',
        displayLimit: pageSize,
        servicesDisplayLimit: servicesPageSize,
      );
      _emitVisible(emit, next);
    } catch (error) {
      emit(
        state.copyWith(
          status: ProductStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void _onProductCategoryChanged(
    ProductCategoryChanged event,
    Emitter<ProductState> emit,
  ) {
    if (event.category == state.selectedCategory) return;
    final next = state.copyWith(
      selectedCategory: event.category,
      displayLimit: pageSize,
    );
    _emitVisible(emit, next);
  }

  void _onProductSearchChanged(
    ProductSearchChanged event,
    Emitter<ProductState> emit,
  ) {
    final next = state.copyWith(
      searchQuery: event.query,
      displayLimit: pageSize,
    );
    _emitVisible(emit, next);
  }

  Future<void> _onProductLoadMore(
    ProductLoadMore event,
    Emitter<ProductState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;

    emit(state.copyWith(isLoadingMore: true));
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final nextLimit = state.displayLimit + pageSize;
    final next = state.copyWith(displayLimit: nextLimit);
    _emitVisible(emit, next.copyWith(isLoadingMore: false));
  }

  Future<void> _onServicesLoadMore(
    ProductServicesLoadMore event,
    Emitter<ProductState> emit,
  ) async {
    if (!state.hasMoreServices || state.isLoadingMoreServices) return;

    emit(state.copyWith(isLoadingMoreServices: true));
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final nextLimit = state.servicesDisplayLimit + servicesPageSize;
    final next = state.copyWith(servicesDisplayLimit: nextLimit);
    _emitVisible(emit, next.copyWith(isLoadingMoreServices: false));
  }

  void _emitVisible(Emitter<ProductState> emit, ProductState base) {
    final matching = _filterProducts(base);
    final visible = matching.take(base.displayLimit).toList(growable: false);
    final visibleServices = base.allServices
        .take(base.servicesDisplayLimit)
        .toList(growable: false);
    emit(
      base.copyWith(
        visibleProducts: visible,
        visibleServices: visibleServices,
        totalMatching: matching.length,
        hasMore: matching.length > base.displayLimit,
        hasMoreServices: base.allServices.length > base.servicesDisplayLimit,
      ),
    );
  }

  List<ProductModel> _filterProducts(ProductState base) {
    Iterable<ProductModel> list = base.allProducts;

    if (base.selectedCategory != 'All') {
      list = list.where(
        (product) => product.displayCategory == base.selectedCategory,
      );
    }

    final query = base.searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((product) {
        return product.title.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query) ||
            product.displayCategory.toLowerCase().contains(query) ||
            product.category.toLowerCase().contains(query);
      });
    }

    return list.toList(growable: false);
  }

  List<String> _extractCategories(List<ProductModel> products) {
    final set = <String>{'All'};
    for (final product in products) {
      final cat = product.displayCategory;
      if (cat.isNotEmpty) set.add(cat);
    }
    return set.toList(growable: false);
  }
}
