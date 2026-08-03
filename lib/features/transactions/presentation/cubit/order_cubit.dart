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
    this.selectedOrder,
    this.loading = false,
    this.detailLoading = false,
    this.error,
    this.detailError,
  });

  final List<OrderModel> orders;
  final OrderModel? selectedOrder;
  final bool loading;
  final bool detailLoading;
  final String? error;
  final String? detailError;

  OrderState copyWith({
    List<OrderModel>? orders,
    OrderModel? selectedOrder,
    bool? loading,
    bool? detailLoading,
    String? error,
    String? detailError,
    bool clearError = false,
    bool clearDetailError = false,
    bool clearSelected = false,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      selectedOrder:
          clearSelected ? null : (selectedOrder ?? this.selectedOrder),
      loading: loading ?? this.loading,
      detailLoading: detailLoading ?? this.detailLoading,
      error: clearError ? null : (error ?? this.error),
      detailError: clearDetailError ? null : (detailError ?? this.detailError),
    );
  }

  @override
  List<Object?> get props => [
        orders,
        selectedOrder,
        loading,
        detailLoading,
        error,
        detailError,
      ];
}
