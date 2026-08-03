import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../shop/data/models/product_model.dart';

class CartCubit extends Cubit<CartState> {
  static const _cartKey = 'guest_cart';

  CartCubit({required this.apiClient}) : super(const CartState(items: []));

  final ApiClient apiClient;

  // ─── Local Persistence ────────────────────────────────────────────────────
  // These methods are ONLY used for guest (unauthenticated) users.
  // Logged-in users use the backend as the single source of truth.

  Future<void> _saveLocalCart() async {
    final prefs = await SharedPreferences.getInstance();
    final data = state.items
        .map((item) => {
              'product': item.product.toJson(),
              'quantity': item.quantity,
              if (item.cartId != null) 'cart_id': item.cartId,
            })
        .toList();
    await prefs.setString(_cartKey, jsonEncode(data));
  }

  Future<void> _clearLocalCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  /// Restores a persisted guest cart from SharedPreferences.
  /// Called on app startup and whenever a guest user re-opens the app.
  Future<void> loadLocalCart() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cartKey);
    if (raw == null) {
      emit(state.copyWith(items: const [], loading: false, clearError: true));
      return;
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      emit(state.copyWith(loading: false));
      return;
    }

    final items = decoded.map<CartItem>((item) {
      final product = ProductModel.fromJson(
        Map<String, dynamic>.from(item['product'] as Map),
      );
      return CartItem(
        product: product,
        quantity: (item['quantity'] as num).toInt(),
        cartId: _parseCartId(item['cart_id'] ?? item['id']),
      );
    }).toList();

    emit(state.copyWith(items: items, loading: false, clearError: true));
  }

  Map<String, dynamic> _addBody(ProductModel product, int quantity) {
    return {
      'product_id': product.id,
      'quantity': quantity,
      if (product.variationId != null) 'variation_id': product.variationId,
      'price': product.price,
    };
  }

  CartItem? _itemFromCartRow(Map raw) {
    final map = Map<String, dynamic>.from(raw);

    Map<String, dynamic> productJson;
    final nested = map['product'];
    if (nested is Map) {
      productJson = Map<String, dynamic>.from(nested);
    } else {
      productJson = {
        'id': map['product_id'],
        'name': 'Product #${map['product_id'] ?? ''}',
        'price': map['price'],
      };
    }

    // Prefer nested variation details when present.
    final variation = map['variation'];
    if (variation is Map) {
      final v = Map<String, dynamic>.from(variation);
      productJson['variation_id'] ??= v['id'] ?? v['variation_id'];
      productJson['price'] ??=
          v['selling_price'] ?? v['price'] ?? v['default_sell_price'];
      if ((productJson['image'] == null ||
              (productJson['image'] as String?)?.isEmpty == true) &&
          v['image'] != null) {
        productJson['image'] = v['image'];
      }
    }

    // Line-level fields take precedence over nested product.
    if (map['product_id'] != null) {
      productJson['id'] ??= map['product_id'];
      productJson['product_id'] ??= map['product_id'];
    }
    if (map['variation_id'] != null) {
      productJson['variation_id'] = map['variation_id'];
    }
    if (map['price'] != null) {
      productJson['price'] = map['price'];
    }

    final product = ProductModel.fromJson(productJson);
    if (product.id == 0) return null;

    final quantity = _parseQty(map['quantity']);
    final cartId = _parseCartId(map['id'] ?? map['cart_id']);
    return CartItem(product: product, quantity: quantity, cartId: cartId);
  }

  int? _parseCartId(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  int _parseQty(dynamic value) {
    if (value is int) return value < 1 ? 1 : value;
    if (value is num) return value.toInt().clamp(1, 999999);
    if (value is String) {
      final parsed = double.tryParse(value)?.toInt();
      if (parsed != null && parsed >= 1) return parsed;
    }
    return 1;
  }

  // ─── Cart Mutations ───────────────────────────────────────────────────────
  // Each method:
  //   1. Emits an optimistic state update immediately (responsive UI)
  //   2. Routes persistence to SharedPreferences (guest) OR backend API (auth)

  Future<void> addProduct(ProductModel product) async {
    // Optimistic update
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere(
      (i) =>
          i.product.id == product.id &&
          i.product.variationId == product.variationId,
    );
    if (index == -1) {
      items.add(CartItem(product: product, quantity: 1));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    }
    emit(state.copyWith(items: items));

    final token = await apiClient.getToken();
    if (token == null || token.isEmpty) {
      await _saveLocalCart();
      return;
    }

    // POST /api/app/cart/add — Bearer token via ApiClient
    final body = _addBody(product, 1);
    debugPrint('[CartAPI] POST ${ApiConstants.baseUrl}${ApiConstants.cartAdd}');
    debugPrint('[CartAPI] payload: $body');
    try {
      final json = await apiClient.post(
        ApiConstants.cartAdd,
        body: body,
        auth: true,
      );
      debugPrint('[CartAPI] add response: $json');
      if (json['success'] == false) {
        debugPrint(
          '[CartAPI] add failed: ${json['message'] ?? json['msg']}',
        );
        return;
      }
      // Refresh so cart_id is available for remove.
      await fetchCart(silent: true);
    } catch (e) {
      debugPrint('[CartAPI] add error: $e');
    }
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return;

    final item = items[index];
    if (quantity <= 0) {
      await removeCartItem(item);
      return;
    }

    items[index] = item.copyWith(quantity: quantity);
    emit(state.copyWith(items: items));

    final token = await apiClient.getToken();
    if (token == null || token.isEmpty) {
      await _saveLocalCart();
      return;
    }

    try {
      await apiClient.post(
        ApiConstants.cartUpdate,
        body: {
          'product_id': productId,
          'quantity': quantity,
          if (item.cartId != null) 'cart_id': item.cartId,
          if (item.product.variationId != null)
            'variation_id': item.product.variationId,
        },
        auth: true,
      );
      await fetchCart(silent: true);
    } catch (e) {
      debugPrint('[CartAPI] updateQuantity error: $e');
    }
  }

  /// POST /api/app/cart/remove with `{ "cart_id": ... }`, then refresh cart.
  Future<void> removeCartItem(CartItem item) async {
    emit(state.copyWith(
      items: state.items
          .where(
            (i) => item.cartId != null
                ? i.cartId != item.cartId
                : i.product.id != item.product.id,
          )
          .toList(),
    ));

    final token = await apiClient.getToken();
    if (token == null || token.isEmpty) {
      await _saveLocalCart();
      return;
    }

    final cartId = item.cartId;
    if (cartId == null) {
      debugPrint('[CartAPI] remove skipped — missing cart_id, refreshing');
      await fetchCart(silent: true);
      return;
    }

    final body = {'cart_id': cartId};
    debugPrint(
      '[CartAPI] POST ${ApiConstants.baseUrl}${ApiConstants.cartRemove}',
    );
    debugPrint('[CartAPI] remove payload: $body');

    try {
      final json = await apiClient.post(
        ApiConstants.cartRemove,
        body: body,
        auth: true,
      );
      debugPrint('[CartAPI] remove response: $json');
    } catch (e) {
      debugPrint('[CartAPI] remove error: $e');
    }

    await fetchCart(silent: true);
  }

  @Deprecated('Use removeCartItem instead')
  Future<void> removeProduct(int productId) async {
    final match = state.items.where((i) => i.product.id == productId);
    if (match.isEmpty) return;
    await removeCartItem(match.first);
  }

  // ─── Fetch ────────────────────────────────────────────────────────────────

  /// Guest → restores from SharedPreferences.
  /// Authenticated → GET /api/app/cart with Bearer token.
  Future<void> fetchCart({bool silent = false}) async {
    if (!silent) {
      emit(state.copyWith(loading: true, clearError: true));
    }

    final token = await apiClient.getToken();
    if (token == null || token.isEmpty) {
      await loadLocalCart();
      return;
    }

    debugPrint('[CartAPI] GET ${ApiConstants.baseUrl}${ApiConstants.cartView}');
    try {
      final json = await apiClient.get(ApiConstants.cartView, auth: true);
      debugPrint('[CartAPI] view response: $json');

      if (json['success'] == false) {
        final message = (json['message'] as String?) ??
            (json['msg'] as String?) ??
            'Failed to load cart';
        debugPrint('[CartAPI] view failed: $message');
        emit(state.copyWith(loading: false, error: message));
        return;
      }

      final rawItems = json['data'];
      if (rawItems is! List) {
        emit(state.copyWith(items: const [], loading: false, clearError: true));
        return;
      }

      final items = <CartItem>[];
      for (final raw in rawItems) {
        if (raw is! Map) continue;
        final item = _itemFromCartRow(raw);
        if (item != null) items.add(item);
      }

      debugPrint('[CartAPI] loaded ${items.length} cart item(s)');
      emit(state.copyWith(items: items, loading: false, clearError: true));
    } catch (e) {
      debugPrint('[CartAPI] view error: $e');
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  // ─── Clear ────────────────────────────────────────────────────────────────

  Future<void> clear() async {
    emit(state.copyWith(items: const []));

    final token = await apiClient.getToken();
    if (token == null || token.isEmpty) {
      await _clearLocalCart();
      return;
    }

    debugPrint(
      '[CartAPI] POST ${ApiConstants.baseUrl}${ApiConstants.cartClear}',
    );
    try {
      final json = await apiClient.post(ApiConstants.cartClear, auth: true);
      debugPrint('[CartAPI] clear response: $json');
    } catch (e) {
      debugPrint('[CartAPI] clear error: $e');
    }
  }

  // ─── Guest → Auth Migration ───────────────────────────────────────────────

  /// Migrates locally stored guest cart items into the authenticated user's
  /// backend cart via POST /api/app/cart/add (with price).
  Future<void> syncGuestCartToBackend() async {
    final snapshot = List<CartItem>.from(state.items);
    if (snapshot.isEmpty) {
      await fetchCart();
      return;
    }

    for (final item in snapshot) {
      final body = _addBody(item.product, item.quantity);
      debugPrint('[CartAPI] sync add payload: $body');
      try {
        final json = await apiClient.post(
          ApiConstants.cartAdd,
          body: body,
          auth: true,
        );
        debugPrint('[CartAPI] sync add response: $json');
      } catch (e) {
        debugPrint('[CartAPI] sync add error: $e');
      }
    }

    await _clearLocalCart();
    await fetchCart();
  }
}

// ─── State ────────────────────────────────────────────────────────────────────

class CartState extends Equatable {
  const CartState({
    required this.items,
    this.loading = false,
    this.error,
  });

  final List<CartItem> items;
  final bool loading;
  final String? error;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  double get subTotal =>
      items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  double get tax => subTotal * 0.18;
  double get delivery => 0;
  double get orderTotal => subTotal + tax + delivery;

  CartState copyWith({
    List<CartItem>? items,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return CartState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [items, loading, error];
}

// ─── Model ────────────────────────────────────────────────────────────────────

class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.quantity,
    this.cartId,
  });

  final ProductModel product;
  final int quantity;

  /// Backend cart row id — required for POST /api/app/cart/remove.
  final int? cartId;

  CartItem copyWith({
    ProductModel? product,
    int? quantity,
    int? cartId,
    bool clearCartId = false,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      cartId: clearCartId ? null : (cartId ?? this.cartId),
    );
  }

  @override
  List<Object?> get props => [product, quantity, cartId];
}
