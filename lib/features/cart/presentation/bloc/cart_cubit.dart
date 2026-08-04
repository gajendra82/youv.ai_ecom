import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../shop/data/models/product_model.dart';
import '../../data/models/cart_offer_model.dart';

class CartCubit extends Cubit<CartState> {
  static const _cartKey = 'guest_cart';

  CartCubit({required this.apiClient}) : super(const CartState(items: []));

  final ApiClient apiClient;

  // ─── Local Persistence ────────────────────────────────────────────────────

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

  Future<void> loadLocalCart() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cartKey);
    if (raw == null) {
      emit(state.copyWith(
        items: const [],
        loading: false,
        clearError: true,
        clearOffers: true,
      ));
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

    emit(state.copyWith(
      items: items,
      loading: false,
      clearError: true,
      clearOffers: true,
    ));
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
    final lineTotal = _parseDouble(map['line_total']);
    final unitPrice = _parseDouble(map['price']);

    CartOfferModel? appliedOffer;
    final rawApplied = map['applied_offer'];
    if (rawApplied is Map) {
      appliedOffer =
          CartOfferModel.fromJson(Map<String, dynamic>.from(rawApplied));
    }

    final applicable = <CartOfferModel>[];
    final rawApplicable = map['applicable_offers'];
    if (rawApplicable is List) {
      for (final entry in rawApplicable) {
        if (entry is! Map) continue;
        applicable.add(
          CartOfferModel.fromJson(Map<String, dynamic>.from(entry)),
        );
      }
    }

    return CartItem(
      product: product,
      quantity: quantity,
      cartId: cartId,
      lineTotal: lineTotal > 0 ? lineTotal : null,
      unitPrice: unitPrice > 0 ? unitPrice : null,
      appliedOffer: appliedOffer,
      applicableOffers: List.unmodifiable(applicable),
    );
  }

  List<CartOfferModel> _parseOffers(dynamic raw, {bool forceApplied = false}) {
    if (raw is! List) return const [];
    final offers = <CartOfferModel>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final offer =
          CartOfferModel.fromJson(Map<String, dynamic>.from(entry));
      offers.add(
        forceApplied && !offer.isApplied
            ? CartOfferModel(
                id: offer.id,
                title: offer.title,
                discountType: offer.discountType,
                discountValue: offer.discountValue,
                estimatedDiscount: offer.estimatedDiscount,
                couponCode: offer.couponCode,
                description: offer.description,
                isApplied: true,
              )
            : offer,
      );
    }
    return List.unmodifiable(offers);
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

  double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim().toLowerCase();
      if (trimmed.isEmpty || trimmed == 'null') return null;
      return double.tryParse(trimmed);
    }
    return null;
  }

  // ─── Cart Mutations ───────────────────────────────────────────────────────

  Future<void> addProduct(ProductModel product) async {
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

      final data = json['data'];
      List rawItems = const [];
      double? apiSubtotal;
      double? apiDiscount;
      double? apiPayable;
      double? apiDelivery;
      var appliedOffers = const <CartOfferModel>[];
      var availableOffers = const <CartOfferModel>[];
      CartShippingInfo? shippingInfo;

      if (data is Map) {
        final map = Map<String, dynamic>.from(data);
        final itemsRaw = map['items'] ?? map['cart_items'] ?? map['data'];
        if (itemsRaw is List) rawItems = itemsRaw;
        apiSubtotal = _parseDouble(map['subtotal']);
        apiDiscount = _parseDouble(map['discount_total']);
        apiPayable = _parseDouble(map['payable_total']);
        apiDelivery = _parseNullableDouble(
          map['shipping_charge'] ??
              map['delivery_charge'] ??
              map['shipping_total'] ??
              map['delivery'],
        );
        appliedOffers = _parseOffers(map['applied_offers'], forceApplied: true);
        availableOffers = _parseOffers(map['available_offers']);
        shippingInfo = CartShippingInfo.fromCartJson(map);
      } else if (data is List) {
        rawItems = data;
      }

      final items = <CartItem>[];
      for (final raw in rawItems) {
        if (raw is! Map) continue;
        final item = _itemFromCartRow(raw);
        if (item != null) items.add(item);
      }

      debugPrint(
        '[CartAPI] loaded ${items.length} item(s), '
        'discount=$apiDiscount, payable=$apiPayable, '
        'offers=${availableOffers.length}, '
        'shipping=${shippingInfo?.hasData}',
      );

      emit(state.copyWith(
        items: items,
        loading: false,
        clearError: true,
        replacePricing: true,
        apiSubtotal:
            apiSubtotal != null && apiSubtotal > 0 ? apiSubtotal : null,
        discountTotal: apiDiscount ?? 0,
        payableTotal:
            apiPayable != null && apiPayable > 0 ? apiPayable : null,
        deliveryCharge: apiDelivery,
        shippingInfo: (shippingInfo != null && shippingInfo.hasData)
            ? shippingInfo
            : null,
        appliedOffers: appliedOffers,
        availableOffers: availableOffers,
      ));
    } catch (e) {
      debugPrint('[CartAPI] view error: $e');
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  // ─── Clear ────────────────────────────────────────────────────────────────

  Future<void> clear() async {
    emit(state.copyWith(items: const [], clearOffers: true));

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

class CartShippingInfo extends Equatable {
  const CartShippingInfo({
    this.threshold,
    this.remaining,
    this.progress,
    this.charge,
    this.isFree = false,
    this.message = '',
  });

  final double? threshold;
  final double? remaining;
  final double? progress;
  final double? charge;
  final bool isFree;
  final String message;

  bool get hasData =>
      threshold != null ||
      remaining != null ||
      progress != null ||
      message.trim().isNotEmpty ||
      isFree;

  factory CartShippingInfo.fromCartJson(Map<String, dynamic> map) {
    double? asDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      if (value is String) {
        final t = value.trim().toLowerCase();
        if (t.isEmpty || t == 'null') return null;
        return double.tryParse(t);
      }
      return null;
    }

    bool asBool(dynamic value) {
      if (value is bool) return value;
      if (value is num) return value != 0;
      if (value is String) {
        final t = value.trim().toLowerCase();
        return t == '1' || t == 'true' || t == 'yes';
      }
      return false;
    }

    final nested = map['free_shipping'] ?? map['shipping'];
    final src = nested is Map
        ? Map<String, dynamic>.from(nested)
        : map;

    final threshold = asDouble(
      src['free_shipping_threshold'] ??
          src['shipping_threshold'] ??
          src['threshold'] ??
          map['free_shipping_threshold'] ??
          map['shipping_threshold'],
    );
    final remaining = asDouble(
      src['free_shipping_remaining'] ??
          src['amount_away'] ??
          src['remaining'] ??
          map['free_shipping_remaining'] ??
          map['amount_away_from_free_shipping'],
    );
    final progress = asDouble(
      src['free_shipping_progress'] ??
          src['progress'] ??
          map['free_shipping_progress'],
    );
    final charge = asDouble(
      src['shipping_charge'] ??
          src['delivery_charge'] ??
          src['charge'] ??
          map['shipping_charge'] ??
          map['delivery_charge'],
    );
    final message = (src['shipping_message'] as String?)?.trim() ??
        (src['free_shipping_message'] as String?)?.trim() ??
        (src['message'] as String?)?.trim() ??
        (map['shipping_message'] as String?)?.trim() ??
        (map['free_shipping_message'] as String?)?.trim() ??
        '';
    final isFree = asBool(
          src['is_free_shipping'] ??
              src['free_shipping'] ??
              map['is_free_shipping'],
        ) ||
        (charge != null && charge <= 0 && threshold != null) ||
        (remaining != null && remaining <= 0 && threshold != null);

    final info = CartShippingInfo(
      threshold: threshold,
      remaining: remaining,
      progress: progress,
      charge: charge,
      isFree: isFree,
      message: message,
    );
    return info.hasData ? info : const CartShippingInfo();
  }

  @override
  List<Object?> get props =>
      [threshold, remaining, progress, charge, isFree, message];
}

class CartState extends Equatable {
  const CartState({
    required this.items,
    this.loading = false,
    this.error,
    this.apiSubtotal,
    this.discountTotal = 0,
    this.payableTotal,
    this.deliveryCharge,
    this.shippingInfo,
    this.appliedOffers = const [],
    this.availableOffers = const [],
  });

  final List<CartItem> items;
  final bool loading;
  final String? error;
  final double? apiSubtotal;
  final double discountTotal;
  final double? payableTotal;
  final double? deliveryCharge;
  final CartShippingInfo? shippingInfo;
  final List<CartOfferModel> appliedOffers;
  final List<CartOfferModel> availableOffers;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  double get subTotal {
    if (apiSubtotal != null && apiSubtotal! > 0) return apiSubtotal!;
    return items.fold(0.0, (sum, item) => sum + item.displayLineTotal);
  }

  double get tax {
    // Prefer API payable when present — no synthetic GST overlay.
    if (payableTotal != null && payableTotal! > 0) return 0;
    return subTotal * 0.18;
  }

  double get delivery {
    if (deliveryCharge != null) return deliveryCharge!;
    if (shippingInfo?.charge != null) return shippingInfo!.charge!;
    return 0;
  }

  bool get hasShippingInfo => shippingInfo?.hasData == true;

  bool get showShippingInBill =>
      deliveryCharge != null || shippingInfo?.charge != null;

  double get orderTotal {
    if (payableTotal != null && payableTotal! > 0) return payableTotal!;
    final computed = subTotal - discountTotal + tax + delivery;
    return computed < 0 ? 0 : computed;
  }

  bool get hasOffers =>
      appliedOffers.isNotEmpty || availableOffers.isNotEmpty;

  CartState copyWith({
    List<CartItem>? items,
    bool? loading,
    String? error,
    bool clearError = false,
    double? apiSubtotal,
    double? discountTotal,
    double? payableTotal,
    double? deliveryCharge,
    CartShippingInfo? shippingInfo,
    List<CartOfferModel>? appliedOffers,
    List<CartOfferModel>? availableOffers,
    bool clearOffers = false,
    bool replacePricing = false,
  }) {
    return CartState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      apiSubtotal: clearOffers
          ? null
          : (replacePricing ? apiSubtotal : (apiSubtotal ?? this.apiSubtotal)),
      discountTotal: clearOffers
          ? 0
          : (replacePricing
              ? (discountTotal ?? 0)
              : (discountTotal ?? this.discountTotal)),
      payableTotal: clearOffers
          ? null
          : (replacePricing ? payableTotal : (payableTotal ?? this.payableTotal)),
      deliveryCharge: clearOffers
          ? null
          : (replacePricing
              ? deliveryCharge
              : (deliveryCharge ?? this.deliveryCharge)),
      shippingInfo: clearOffers
          ? null
          : (replacePricing
              ? shippingInfo
              : (shippingInfo ?? this.shippingInfo)),
      appliedOffers: clearOffers
          ? const []
          : (appliedOffers ?? this.appliedOffers),
      availableOffers: clearOffers
          ? const []
          : (availableOffers ?? this.availableOffers),
    );
  }

  @override
  List<Object?> get props => [
        items,
        loading,
        error,
        apiSubtotal,
        discountTotal,
        payableTotal,
        deliveryCharge,
        shippingInfo,
        appliedOffers,
        availableOffers,
      ];
}

// ─── Model ────────────────────────────────────────────────────────────────────

class CartItem extends Equatable {
  const CartItem({
    required this.product,
    required this.quantity,
    this.cartId,
    this.lineTotal,
    this.unitPrice,
    this.appliedOffer,
    this.applicableOffers = const [],
  });

  final ProductModel product;
  final int quantity;
  final int? cartId;
  final double? lineTotal;
  final double? unitPrice;
  final CartOfferModel? appliedOffer;
  final List<CartOfferModel> applicableOffers;

  double get displayUnitPrice =>
      (unitPrice != null && unitPrice! > 0) ? unitPrice! : product.price;

  double get displayLineTotal {
    if (lineTotal != null && lineTotal! > 0) return lineTotal!;
    return displayUnitPrice * quantity;
  }

  CartItem copyWith({
    ProductModel? product,
    int? quantity,
    int? cartId,
    bool clearCartId = false,
    double? lineTotal,
    double? unitPrice,
    CartOfferModel? appliedOffer,
    List<CartOfferModel>? applicableOffers,
    bool clearAppliedOffer = false,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      cartId: clearCartId ? null : (cartId ?? this.cartId),
      lineTotal: lineTotal ?? this.lineTotal,
      unitPrice: unitPrice ?? this.unitPrice,
      appliedOffer:
          clearAppliedOffer ? null : (appliedOffer ?? this.appliedOffer),
      applicableOffers: applicableOffers ?? this.applicableOffers,
    );
  }

  @override
  List<Object?> get props => [
        product,
        quantity,
        cartId,
        lineTotal,
        unitPrice,
        appliedOffer,
        applicableOffers,
      ];
}
