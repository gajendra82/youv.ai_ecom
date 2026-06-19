import 'models/payment_checkout_request.dart';
import 'models/payment_result.dart';

/// Platform-agnostic payment gateway abstraction.
abstract class PaymentService {
  Future<void> init();

  /// Opens Razorpay checkout and completes when the user pays or cancels.
  Future<PaymentSuccessResult> openCheckout(PaymentCheckoutRequest request);

  void dispose();
}

/// Thrown when the user dismisses the Razorpay modal.
class PaymentCancelledException implements Exception {
  const PaymentCancelledException([this.message = 'Payment cancelled']);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when Razorpay returns a payment error.
class PaymentGatewayException implements Exception {
  const PaymentGatewayException(this.failure);

  final PaymentFailureResult failure;

  @override
  String toString() => failure.message;
}
