import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shop/data/models/product_model.dart';

class WishlistCubit extends Cubit<WishlistState> {
  static const _key = 'wishlist_products';

  WishlistCubit() : super(const WishlistState()) {
    load();
  }

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) {
        emit(const WishlistState(loading: false));
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        emit(const WishlistState(loading: false));
        return;
      }
      final items = decoded
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .where((p) => p.id > 0)
          .toList(growable: false);
      emit(WishlistState(items: items, loading: false));
    } catch (e) {
      debugPrint('[Wishlist] load error: $e');
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> _persist(List<ProductModel> items) async {
    final prefs = await SharedPreferences.getInstance();
    final data = items.map((p) => p.toJson()).toList();
    await prefs.setString(_key, jsonEncode(data));
  }

  bool contains(int productId) =>
      state.items.any((p) => p.id == productId);

  Future<void> toggle(ProductModel product) async {
    if (product.id <= 0) return;
    final items = List<ProductModel>.from(state.items);
    final index = items.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      items.removeAt(index);
    } else {
      items.insert(0, product);
    }
    emit(state.copyWith(items: items, clearError: true));
    await _persist(items);
  }

  Future<void> remove(int productId) async {
    final items =
        state.items.where((p) => p.id != productId).toList(growable: false);
    emit(state.copyWith(items: items, clearError: true));
    await _persist(items);
  }

  Future<void> clear() async {
    emit(const WishlistState());
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

class WishlistState extends Equatable {
  const WishlistState({
    this.items = const [],
    this.loading = false,
    this.error,
  });

  final List<ProductModel> items;
  final bool loading;
  final String? error;

  int get count => items.length;

  WishlistState copyWith({
    List<ProductModel>? items,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return WishlistState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [items, loading, error];
}
