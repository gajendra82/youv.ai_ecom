import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/order_model.dart';
import '../../data/services/order_api.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderCubit({required ApiClient apiClient})
      : _orderApi = OrderApi(apiClient),
        super(const OrderState());

  final OrderApi _orderApi;

  Future<void> loadOrders({String reason = 'manual'}) async {
    debugPrint('[OrderCubit] loadOrders start ($reason)');
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final orders = await _orderApi.getOrders();
      emit(state.copyWith(
        orders: orders,
        loading: false,
        clearError: true,
      ));
      debugPrint('[OrderCubit] loadOrders success: ${orders.length}');
    } catch (e) {
      debugPrint('[OrderCubit] loadOrders failed: $e');
      emit(state.copyWith(
        loading: false,
        error: e.toString(),
      ));
    }
  }

  /// Incomplete / in-progress orders for the dashboard.
  Future<void> loadRecentOrders({
    String reason = 'manual',
    int limit = 10,
  }) async {
    debugPrint('[OrderCubit] loadRecentOrders start ($reason)');
    emit(state.copyWith(recentLoading: true, clearRecentError: true));
    try {
      final orders = await _orderApi.getRecentOrders(limit: limit);
      emit(state.copyWith(
        recentOrders: orders,
        recentLoading: false,
        clearRecentError: true,
      ));
      debugPrint('[OrderCubit] loadRecentOrders success: ${orders.length}');
    } catch (e) {
      debugPrint('[OrderCubit] loadRecentOrders failed: $e');
      emit(state.copyWith(
        recentLoading: false,
        recentError: e.toString(),
      ));
    }
  }

  Future<OrderModel?> loadOrderDetail(int id, {String reason = 'open'}) async {
    debugPrint('[OrderCubit] loadOrderDetail id=$id ($reason)');
    emit(state.copyWith(detailLoading: true, clearDetailError: true));
    try {
      final order = await _orderApi.getOrderDetail(id);
      emit(state.copyWith(
        selectedOrder: order,
        detailLoading: false,
        clearDetailError: true,
      ));
      return order;
    } catch (e) {
      debugPrint('[OrderCubit] loadOrderDetail failed: $e');
      emit(state.copyWith(
        detailLoading: false,
        detailError: e.toString(),
      ));
      return null;
    }
  }

  void clearOrders() {
    emit(const OrderState());
  }
}

class OrderState extends Equatable {
  const OrderState({
    this.orders = const [],
    this.recentOrders = const [],
    this.selectedOrder,
    this.loading = false,
    this.recentLoading = false,
    this.detailLoading = false,
    this.error,
    this.recentError,
    this.detailError,
  });

  final List<OrderModel> orders;
  final List<OrderModel> recentOrders;
  final OrderModel? selectedOrder;
  final bool loading;
  final bool recentLoading;
  final bool detailLoading;
  final String? error;
  final String? recentError;
  final String? detailError;

  OrderState copyWith({
    List<OrderModel>? orders,
    List<OrderModel>? recentOrders,
    OrderModel? selectedOrder,
    bool? loading,
    bool? recentLoading,
    bool? detailLoading,
    String? error,
    String? recentError,
    String? detailError,
    bool clearError = false,
    bool clearRecentError = false,
    bool clearDetailError = false,
    bool clearSelected = false,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      recentOrders: recentOrders ?? this.recentOrders,
      selectedOrder:
          clearSelected ? null : (selectedOrder ?? this.selectedOrder),
      loading: loading ?? this.loading,
      recentLoading: recentLoading ?? this.recentLoading,
      detailLoading: detailLoading ?? this.detailLoading,
      error: clearError ? null : (error ?? this.error),
      recentError: clearRecentError ? null : (recentError ?? this.recentError),
      detailError: clearDetailError ? null : (detailError ?? this.detailError),
    );
  }

  @override
  List<Object?> get props => [
        orders,
        recentOrders,
        selectedOrder,
        loading,
        recentLoading,
        detailLoading,
        error,
        recentError,
        detailError,
      ];
}
