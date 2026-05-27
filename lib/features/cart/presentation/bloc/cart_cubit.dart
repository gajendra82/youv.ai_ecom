import 'dart:convert';

import 'package:equatable/equatable.dart';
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
    if (raw == null) return;

    final decoded = jsonDecode(raw);
    if (decoded is! List) return;

    final items = decoded.map<CartItem>((item) {
      final product = ProductModel.fromJson(
        Map<String, dynamic>.from(item['product'] as Map),
      );
      return CartItem(
        product: product,
        quantity: (item['quantity'] as num).toInt(),
      );
    }).toList();

    emit(CartState(items: items));
  }

  // ─── Cart Mutations ───────────────────────────────────────────────────────
  // Each method:
  //   1. Emits an optimistic state update immediately (responsive UI)
  //   2. Routes persistence to SharedPreferences (guest) OR backend API (auth)

  Future<void> addProduct(ProductModel product) async {
    // Optimistic update
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((i) => i.product.id == product.id);
    if (index == -1) {
      items.add(CartItem(product: product, quantity: 1));
    } else {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    }
    emit(CartState(items: items));

    final token = await apiClient.getToken();
    if (token == null) {
      // Guest: SharedPreferences is the source of truth
      await _saveLocalCart();
    } else {
      // Authenticated: backend DB is the source of truth — no local write
      try {
        await apiClient.post(
          ApiConstants.cartAdd,
          body: {
            'product_id': product.id,
            'variation_id': product.variationId,
            'quantity': 1,
          },
        );
      } catch (_) {}
    }
  }

  Future<void> updateQuantity(int productId, int quantity) async {
    // Optimistic update
    final items = List<CartItem>.from(state.items);
    final index = items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return;

    if (quantity <= 0) {
      items.removeAt(index);
    } else {
      items[index] = items[index].copyWith(quantity: quantity);
    }
    emit(CartState(items: items));

    final token = await apiClient.getToken();
    if (token == null) {
      await _saveLocalCart();
    } else {
      try {
        await apiClient.post(
          ApiConstants.cartUpdate,
          body: {
            'product_id': productId,
            'quantity': quantity < 0 ? 0 : quantity,
          },
        );
      } catch (_) {}
    }
  }

  Future<void> removeProduct(int productId) async {
    // Optimistic update
    emit(CartState(
      items: state.items.where((i) => i.product.id != productId).toList(),
    ));

    final token = await apiClient.getToken();
    if (token == null) {
      await _saveLocalCart();
    } else {
      try {
        await apiClient.post(
          ApiConstants.cartRemove,
          body: {'product_id': productId},
        );
      } catch (_) {}
    }
  }

  // ─── Fetch ────────────────────────────────────────────────────────────────

  /// Guest → restores from SharedPreferences.
  /// Authenticated → fetches authoritative state from backend.
  Future<void> fetchCart() async {
    final token = await apiClient.getToken();
    if (token == null) {
      await loadLocalCart();
      return;
    }

    try {
      final json = await apiClient.get(ApiConstants.cartView);
      if (json['success'] == false) return;

      final rawItems = json['data'] ?? json['cart_items'] ?? [];
      if (rawItems is! List) return;

      final items = <CartItem>[];
      for (final raw in rawItems) {
        if (raw is! Map<String, dynamic>) continue;
        final productJson = raw['product'] is Map<String, dynamic>
            ? raw['product'] as Map<String, dynamic>
            : raw;
        final product = ProductModel.fromJson(productJson);
        final quantity = (raw['quantity'] as num?)?.toInt() ?? 1;
        items.add(CartItem(product: product, quantity: quantity));
      }

      emit(CartState(items: items));
    } catch (_) {
      // Silently fail — keep existing state
    }
  }

  // ─── Clear ────────────────────────────────────────────────────────────────

  Future<void> clear() async {
    emit(const CartState(items: []));

    final token = await apiClient.getToken();
    if (token == null) {
      await _clearLocalCart();
    } else {
      try {
        await apiClient.post(ApiConstants.cartClear);
      } catch (_) {}
    }
  }

  // ─── Guest → Auth Migration ───────────────────────────────────────────────

  /// Migrates locally stored guest cart items into the authenticated user's
  /// backend cart. Must be called immediately after every successful login or
  /// registration, before continuing the checkout (or any other) flow.
  ///
  /// Algorithm:
  ///   1. Snapshot the in-memory guest items (captured before any awaits).
  ///   2. POST each item to /app/cart/add — best-effort, continues on error.
  ///   3. Delete the guest_cart SharedPreferences key unconditionally.
  ///   4. Pull the authoritative backend cart and emit it as the new state.
  ///
  /// After this call returns, SharedPreferences has no guest_cart and
  /// the Cubit state reflects the merged server-side cart.
  Future<void> syncGuestCartToBackend() async {
    final snapshot = List<CartItem>.from(state.items);
    if (snapshot.isEmpty) {
      // Nothing to migrate; still fetch in case the user has a prior server cart
      await fetchCart();
      return;
    }

    for (final item in snapshot) {
      try {
        await apiClient.post(
          ApiConstants.cartAdd,
          body: {
            'product_id': item.product.id,
            'variation_id': item.product.variationId,
            'quantity': item.quantity,
          },
        );
      } catch (_) {
        // Continue migrating remaining items even if one fails
      }
    }

    // Guest copy is no longer needed — remove before fetching backend state
    await _clearLocalCart();

    // Replace optimistic local state with the authoritative server-side cart
    await fetchCart();
  }
}

// ─── State ────────────────────────────────────────────────────────────────────

class CartState extends Equatable {
  const CartState({required this.items});

  final List<CartItem> items;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  double get subTotal =>
      items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));
  double get tax => subTotal * 0.18;
  double get delivery => 0;
  double get orderTotal => subTotal + tax + delivery;

  @override
  List<Object?> get props => [items];
}

// ─── Model ────────────────────────────────────────────────────────────────────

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
