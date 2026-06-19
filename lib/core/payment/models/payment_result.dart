import 'package:equatable/equatable.dart';

/// Successful Razorpay payment payload.
class PaymentSuccessResult extends Equatable {
  const PaymentSuccessResult({
    required this.paymentId,
    required this.orderId,
    required this.signature,
    this.walletName,
  });

  final String paymentId;
  final String orderId;
  final String signature;
  final String? walletName;

  factory PaymentSuccessResult.fromMap(Map<String, dynamic> map) {
    return PaymentSuccessResult(
      paymentId: map['razorpay_payment_id']?.toString() ?? '',
      orderId: map['razorpay_order_id']?.toString() ?? '',
      signature: map['razorpay_signature']?.toString() ?? '',
      walletName: map['wallet_name']?.toString(),
    );
  }

  @override
  List<Object?> get props => [paymentId, orderId, signature, walletName];
}

/// Failed or cancelled Razorpay payment.
class PaymentFailureResult extends Equatable {
  const PaymentFailureResult({
    required this.message,
    this.code,
    this.raw,
  });

  final String message;
  final String? code;
  final Map<String, dynamic>? raw;

  @override
  List<Object?> get props => [message, code, raw];
}

/// External wallet selection event (e.g. Paytm).
class PaymentExternalWalletResult extends Equatable {
  const PaymentExternalWalletResult({required this.walletName});

  final String walletName;

  @override
  List<Object?> get props => [walletName];
}
