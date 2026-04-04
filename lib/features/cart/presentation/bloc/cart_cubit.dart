import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../shop/data/models/product_model.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit({required this.apiClient}) : super(const CartState(items: []));

  final ApiClient apiClient;

  /// Add a product to the server-side cart and update local state.
  Future<void> addProduct(ProductModel product) async {
    // Optimistic local update
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((item) => item.product.id == product.id);

    if (index == -1) {
      items.add(CartItem(product: product, quantity: 1));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    }
    emit(CartState(items: items));

    // Fire-and-forget API call
    try {
      await apiClient.post(
        ApiConstants.cartAdd,
        body: {
          'product_id': product.id,
          'variation_id': product.variationId,
          'quantity': 1,
        },
      );
    } catch (_) {
      // Keep local state — cart will be synced on next fetchCart
    }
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

  /// Fetch the cart from the server and replace local state.
  Future<void> fetchCart() async {
    try {
      final json = await apiClient.get(ApiConstants.cartView);
      if (json['success'] == false) return;

      final rawItems = json['data'] ?? json['cart_items'] ?? [];
      if (rawItems is! List) return;

      final items = <CartItem>[];
      for (final raw in rawItems) {
        if (raw is! Map<String, dynamic>) continue;

        // Cart item may nest product data
        final productJson = raw['product'] is Map<String, dynamic>
            ? raw['product'] as Map<String, dynamic>
            : raw;

        final product = ProductModel.fromJson(productJson);
        final quantity = (raw['quantity'] as num?)?.toInt() ?? 1;
        items.add(CartItem(product: product, quantity: quantity));
      }

      emit(CartState(items: items));
    } catch (_) {
      // Silently fail — keep existing local cart
    }
  }

  /// Clear the server-side cart and local state.
  Future<void> clear() async {
    emit(const CartState(items: []));
    try {
      await apiClient.post(ApiConstants.cartClear);
    } catch (_) {
      // Already cleared locally
    }
  }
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
