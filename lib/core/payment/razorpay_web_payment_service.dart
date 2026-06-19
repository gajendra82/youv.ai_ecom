import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'models/payment_checkout_request.dart';
import 'models/payment_result.dart';
import 'payment_service.dart';

/// Razorpay Checkout.js integration for Flutter Web.
class RazorpayPaymentService implements PaymentService {
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    debugPrint('[PaymentService:Web] Razorpay web checkout initialized');
    _initialized = true;
  }

  @override
  Future<PaymentSuccessResult> openCheckout(
    PaymentCheckoutRequest request,
  ) async {
    await init();

    final keyId = AppConfig.razorpayKeyId;
    if (keyId.isEmpty) {
      throw const PaymentGatewayException(
        PaymentFailureResult(
          message:
              'Razorpay Key ID is not configured. Add RAZORPAY_KEY_ID to .env',
        ),
      );
    }

    debugPrint(
      '[PaymentService:Web] Opening checkout amount=₹${request.amountInRupees}',
    );

    final options = <String, dynamic>{
      'key': keyId,
      'amount': request.amountInPaise,
      'currency': 'INR',
      'name': 'YouV.AI',
      'description': request.description,
      'prefill': <String, String>{
        if (request.customerName.isNotEmpty) 'name': request.customerName,
        if (request.customerEmail.isNotEmpty) 'email': request.customerEmail,
        if (request.customerPhone.isNotEmpty) 'contact': request.customerPhone,
      },
      'theme': <String, String>{'color': '#8B3A2A'},
    };

    if (request.orderId != null && request.orderId!.isNotEmpty) {
      options['order_id'] = request.orderId;
    }

    try {
      final jsResult =
          await openRazorpayCheckout(jsonEncode(options).toJS).toDart;
      final map = _toDartMap(jsResult);
      final success = PaymentSuccessResult.fromMap(map);
      debugPrint(
        '[PaymentService:Web] Payment success paymentId=${success.paymentId}',
      );
      return success;
    } on PaymentCancelledException {
      rethrow;
    } on PaymentGatewayException {
      rethrow;
    } catch (e, st) {
      debugPrint('[PaymentService:Web] Payment error: $e\n$st');
      final failure = _failureFromUnknown(e);
      if (failure.code == 'USER_CANCELLED') {
        throw PaymentCancelledException(failure.message);
      }
      throw PaymentGatewayException(failure);
    }
  }

  @override
  void dispose() {}

  Map<String, dynamic> _toDartMap(JSAny? value) {
    if (value == null) return {};
    final dart = value.dartify();
    if (dart is Map) {
      return Map<String, dynamic>.from(dart);
    }
    return {};
  }

  PaymentFailureResult _failureFromUnknown(Object error) {
    if (error is JSAny) {
      final dart = error.dartify();
      if (dart is Map) {
        final map = Map<String, dynamic>.from(dart);
        return PaymentFailureResult(
          message: map['description']?.toString() ??
              map['message']?.toString() ??
              'Payment failed',
          code: map['code']?.toString(),
          raw: map,
        );
      }
    }
    return PaymentFailureResult(message: error.toString());
  }
}

@JS('openRazorpayCheckout')
external JSPromise<JSAny?> openRazorpayCheckout(JSString optionsJson);
