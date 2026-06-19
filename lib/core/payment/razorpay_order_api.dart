import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import '../network/api_client.dart';

/// Creates a Razorpay order on the backend (requires server-side secret).
///
/// Returns `null` when the endpoint is unavailable so checkout can still
/// attempt payment with amount-only (test keys may require order id).
class RazorpayOrderApi {
  RazorpayOrderApi(this._apiClient);

  final ApiClient _apiClient;

  Future<String?> createOrder(double amountInRupees) async {
    debugPrint(
      '[RazorpayOrderApi] createOrder amount=₹$amountInRupees',
    );
    try {
      final json = await _apiClient.post(
        ApiConstants.razorpayCreateOrder,
        body: {
          'amount': amountInRupees,
          'currency': 'INR',
        },
      );

      final data = json['data'];
      final orderId = data is Map
          ? data['order_id']?.toString() ?? data['id']?.toString()
          : json['order_id']?.toString() ?? json['id']?.toString();

      if (orderId != null && orderId.isNotEmpty) {
        debugPrint('[RazorpayOrderApi] order created id=$orderId');
        return orderId;
      }

      debugPrint('[RazorpayOrderApi] response missing order_id');
      return null;
    } catch (e) {
      debugPrint('[RazorpayOrderApi] createOrder failed (optional): $e');
      return null;
    }
  }
}
