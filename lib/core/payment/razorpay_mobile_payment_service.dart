import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../config/app_config.dart';
import 'models/payment_checkout_request.dart';
import 'models/payment_result.dart';
import 'payment_service.dart';

/// Razorpay Flutter SDK integration for Android and iOS.
class RazorpayPaymentService implements PaymentService {
  Razorpay? _razorpay;
  Completer<PaymentSuccessResult>? _completer;

  @override
  Future<void> init() async {
    _razorpay ??= Razorpay();
    _razorpay!
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess)
      ..on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError)
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
    debugPrint('[PaymentService:Mobile] Razorpay mobile SDK initialized');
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

    if (_completer != null && !_completer!.isCompleted) {
      throw const PaymentGatewayException(
        PaymentFailureResult(message: 'A payment is already in progress'),
      );
    }

    debugPrint(
      '[PaymentService:Mobile] Opening checkout amount=₹${request.amountInRupees}',
    );

    _completer = Completer<PaymentSuccessResult>();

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

    _razorpay!.open(options);
    return _completer!.future;
  }

  void _onPaymentSuccess(PaymentSuccessResponse response) {
    debugPrint(
      '[PaymentService:Mobile] Payment success paymentId=${response.paymentId}',
    );
    final result = PaymentSuccessResult(
      paymentId: response.paymentId ?? '',
      orderId: response.orderId ?? '',
      signature: response.signature ?? '',
    );
    _completer?.complete(result);
    _completer = null;
  }

  void _onPaymentError(PaymentFailureResponse response) {
    debugPrint(
      '[PaymentService:Mobile] Payment failure code=${response.code} '
      'message=${response.message}',
    );
    final failure = PaymentFailureResult(
      message: response.message ?? 'Payment failed',
      code: response.code?.toString(),
      raw: {
        'code': response.code,
        'message': response.message,
      },
    );
    _completer?.completeError(PaymentGatewayException(failure));
    _completer = null;
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    debugPrint(
      '[PaymentService:Mobile] External wallet selected: ${response.walletName}',
    );
  }

  @override
  void dispose() {
    _razorpay?.clear();
    _razorpay = null;
    _completer = null;
  }
}
