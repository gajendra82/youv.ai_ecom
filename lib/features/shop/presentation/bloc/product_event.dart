part of 'product_bloc.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

final class ProductsRequested extends ProductEvent {
  const ProductsRequested();
}

final class ProductCategoryChanged extends ProductEvent {
  const ProductCategoryChanged(this.category);

  final String category;

  @override
  List<Object?> get props => [category];
}

final class ProductSearchChanged extends ProductEvent {
  const ProductSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ProductLoadMore extends ProductEvent {
  const ProductLoadMore();
}

final class ProductServicesLoadMore extends ProductEvent {
  const ProductServicesLoadMore();
}
