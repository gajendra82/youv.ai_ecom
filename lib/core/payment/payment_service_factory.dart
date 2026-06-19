import 'package:flutter/foundation.dart';

import 'payment_service.dart';
import 'razorpay_mobile_payment_service.dart'
    if (dart.library.html) 'razorpay_web_payment_service.dart' as platform;

/// Creates the correct [PaymentService] for the current platform.
class PaymentServiceFactory {
  PaymentServiceFactory._();

  static PaymentService create() {
    final service = platform.RazorpayPaymentService();
    debugPrint('[PaymentServiceFactory] Using ${service.runtimeType}');
    return service;
  }
}
