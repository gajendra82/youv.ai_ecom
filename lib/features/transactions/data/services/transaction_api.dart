import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/transaction_model.dart';

class TransactionApi {
  TransactionApi(this._apiClient);

  final ApiClient _apiClient;

  static const _path = ApiConstants.transactions;

  String _urlForPage(int page) => '${ApiConstants.baseUrl}$_path?page=$page';

  /// GET baseUrl/app/transactions
  Future<TransactionsResult> getTransactions({int page = 1}) async {
    final path = '$_path?page=$page';
    final url = _urlForPage(page);

    debugPrint('[TransactionAPI] GET $url');

    try {
      final result = await _apiClient.getAtWithMeta(
        ApiConstants.baseUrl,
        path,
      );

      debugPrint(
        '[TransactionAPI] HTTP ${result.statusCode} url=${result.url}',
      );

      final json = result.body;

      if (json['success'] == false) {
        final message = (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Failed to load transactions';
        debugPrint('[TransactionAPI] error response: $message');
        throw Exception(message);
      }

      final data = json['data'];
      if (data is! Map<String, dynamic>) {
        debugPrint('[TransactionAPI] unexpected data format: $data');
        return const TransactionsResult(transactions: []);
      }

      final rawTransactions = data['transactions'];
      final transactions = rawTransactions is List
          ? rawTransactions
              .whereType<Map<String, dynamic>>()
              .map(TransactionModel.fromJson)
              .toList()
          : <TransactionModel>[];

      TransactionCustomerModel? customer;
      final rawCustomer = data['customer'];
      if (rawCustomer is Map<String, dynamic>) {
        customer = TransactionCustomerModel.fromJson(rawCustomer);
      }

      final pagination = data['pagination'];
      if (pagination is Map<String, dynamic>) {
        final parsed = TransactionsResult(
          customer: customer,
          transactions: transactions,
          currentPage: _parseInt(pagination['current_page'], fallback: page),
          perPage: _parseInt(pagination['per_page'], fallback: 15),
          total: _parseInt(pagination['total']),
          lastPage: _parseInt(pagination['last_page'], fallback: 1),
        );
        debugPrint(
          '[TransactionAPI] success: ${transactions.length} transaction(s), '
          'total=${parsed.total}',
        );
        return parsed;
      }

      debugPrint(
        '[TransactionAPI] success: ${transactions.length} transaction(s)',
      );
      return TransactionsResult(
        customer: customer,
        transactions: transactions,
      );
    } on ApiException catch (e) {
      debugPrint(
        '[TransactionAPI] HTTP ${e.statusCode ?? '?'} failed: ${e.message}',
      );
      rethrow;
    } catch (e) {
      debugPrint('[TransactionAPI] unexpected error: $e');
      rethrow;
    }
  }

  static int _parseInt(dynamic v, {int fallback = 0}) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }
}
