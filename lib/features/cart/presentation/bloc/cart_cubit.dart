import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../shop/data/models/product_model.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState(items: []));

  void addProduct(ProductModel product) {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((item) => item.product.id == product.id);

    if (index == -1) {
      items.add(CartItem(product: product, quantity: 1));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    }

    emit(CartState(items: items));
  }

  void updateQuantity(int productId, int quantity) {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((item) => item.product.id == productId);
    if (index == -1) return;

    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: quantity);
    }

    emit(CartState(items: items));
  }

  void removeProduct(int productId) {
    emit(
      CartState(
        items: state.items
            .where((item) => item.product.id != productId)
            .toList(),
      ),
    );
  }

  void clear() => emit(const CartState(items: []));
}

class CartState extends Equatable {
  const CartState({required this.items});

  final List<CartItem> items;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  double get subTotal =>
      items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  double get tax => subTotal * 0.18;
  double get delivery => items.isEmpty ? 0 : 0;
  double get orderTotal => subTotal + tax + delivery;

  @override
  List<Object?> get props => [items];
}

class CartItem extends Equatable {
  const CartItem({required this.product, required this.quantity});

  final ProductModel product;
  final int quantity;

  CartItem copyWith({ProductModel? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [product, quantity];
}
