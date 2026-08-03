import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/order_model.dart';

class OrderApi {
  OrderApi(this._apiClient);

  final ApiClient _apiClient;

  static const _path = ApiConstants.orders;

  /// GET /api/app/orders
  Future<List<OrderModel>> getOrders() async {
    final url = '${ApiConstants.baseUrl}$_path';
    debugPrint('[OrderAPI] GET $url');

    try {
      final json = await _apiClient.get(_path, auth: true);
      debugPrint('[OrderAPI] list response: $json');

      if (json['success'] == false) {
        final message = (json['message'] as String?) ??
            (json['msg'] as String?) ??
            'Failed to load orders';
        throw Exception(message);
      }

      final raw = json['data'];
      if (raw is! List) {
        debugPrint('[OrderAPI] empty/unexpected data: $raw');
        return const [];
      }

      final orders = raw
          .whereType<Map>()
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);

      debugPrint('[OrderAPI] loaded ${orders.length} order(s)');
      return orders;
    } catch (e, st) {
      debugPrint('[OrderAPI] list failed: $e');
      debugPrint('[OrderAPI] stack: $st');
      rethrow;
    }
  }

  /// GET /api/app/orders/{id}
  Future<OrderModel> getOrderDetail(int id) async {
    final path = '$_path/$id';
    final url = '${ApiConstants.baseUrl}$path';
    debugPrint('[OrderAPI] GET $url');

    try {
      final json = await _apiClient.get(path, auth: true);
      debugPrint('[OrderAPI] detail response: $json');

      if (json['success'] == false) {
        final message = (json['message'] as String?) ??
            (json['msg'] as String?) ??
            'Failed to load order';
        throw Exception(message);
      }

      final raw = json['data'];
      if (raw is! Map) {
        throw Exception('Invalid order detail response');
      }

      final order = OrderModel.fromJson(Map<String, dynamic>.from(raw));
      debugPrint(
        '[OrderAPI] detail loaded order_id=${order.orderId} items=${order.items.length}',
      );
      return order;
    } catch (e, st) {
      debugPrint('[OrderAPI] detail failed: $e');
      debugPrint('[OrderAPI] stack: $st');
      rethrow;
    }
  }
}
