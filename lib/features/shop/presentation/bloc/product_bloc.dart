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
  }

  final ProductRepository _repository;

  Future<void> _onProductsRequested(
    ProductsRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(status: ProductStatus.loading, errorMessage: null));
    try {
      final products = await _repository.fetchProducts();
      final categories = _extractCategories(products);
      emit(
        state.copyWith(
          status: ProductStatus.success,
          allProducts: products,
          visibleProducts: products,
          categories: categories,
          selectedCategory: 'All',
        ),
      );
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
    if (event.category == 'All') {
      emit(
        state.copyWith(
          selectedCategory: event.category,
          visibleProducts: state.allProducts,
        ),
      );
      return;
    }

    final filtered = state.allProducts
        .where((product) => product.displayCategory == event.category)
        .toList(growable: false);

    emit(
      state.copyWith(
        selectedCategory: event.category,
        visibleProducts: filtered,
      ),
    );
  }

  List<String> _extractCategories(List<ProductModel> products) {
    final set = <String>{'All'};
    for (final product in products) {
      set.add(product.displayCategory);
    }
    return set.toList(growable: false);
  }
}
