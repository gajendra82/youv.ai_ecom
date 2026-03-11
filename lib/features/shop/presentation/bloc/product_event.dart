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
