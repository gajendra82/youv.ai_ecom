import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/transaction_model.dart';
import '../../data/services/transaction_api.dart';

class TransactionCubit extends Cubit<TransactionState> {
  TransactionCubit({required ApiClient apiClient})
      : _transactionApi = TransactionApi(apiClient),
        super(const TransactionState());

  final TransactionApi _transactionApi;

  Future<void> loadTransactions({
    int page = 1,
    String reason = 'manual',
  }) async {
    debugPrint('[TransactionCubit] load start ($reason) page=$page');

    emit(state.copyWith(loading: true, error: null));
    try {
      final result = await _transactionApi.getTransactions(page: page);
      emit(state.copyWith(
        transactions: result.transactions,
        customer: result.customer,
        loading: false,
        currentPage: result.currentPage,
        perPage: result.perPage,
        total: result.total,
        lastPage: result.lastPage,
      ));
      debugPrint(
        '[TransactionCubit] load success ($reason): '
        '${result.transactions.length} transaction(s)',
      );
    } catch (e) {
      debugPrint('[TransactionCubit] load failed ($reason): $e');
      emit(state.copyWith(
        loading: false,
        error: 'Could not load transactions. Check your connection.',
      ));
    }
  }

  void clearTransactions() {
    debugPrint('[TransactionCubit] clearing cached transactions');
    emit(const TransactionState());
  }
}

class TransactionState extends Equatable {
  const TransactionState({
    this.transactions = const [],
    this.customer,
    this.loading = false,
    this.error,
    this.currentPage = 1,
    this.perPage = 15,
    this.total = 0,
    this.lastPage = 1,
  });

  final List<TransactionModel> transactions;
  final TransactionCustomerModel? customer;
  final bool loading;
  final String? error;
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  TransactionState copyWith({
    List<TransactionModel>? transactions,
    TransactionCustomerModel? customer,
    bool? loading,
    String? error,
    int? currentPage,
    int? perPage,
    int? total,
    int? lastPage,
    bool clearError = false,
    bool clearCustomer = false,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      customer: clearCustomer ? null : (customer ?? this.customer),
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      currentPage: currentPage ?? this.currentPage,
      perPage: perPage ?? this.perPage,
      total: total ?? this.total,
      lastPage: lastPage ?? this.lastPage,
    );
  }

  @override
  List<Object?> get props => [
        transactions,
        customer,
        loading,
        error,
        currentPage,
        perPage,
        total,
        lastPage,
      ];
}
