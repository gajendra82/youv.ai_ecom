import 'package:equatable/equatable.dart';

/// Input required to open a Razorpay (or COD) checkout session.
class PaymentCheckoutRequest extends Equatable {
  const PaymentCheckoutRequest({
    required this.amountInRupees,
    required this.method,
    required this.provider,
    this.orderId,
    this.customerName = '',
    this.customerEmail = '',
    this.customerPhone = '',
    this.description = 'YouV.AI Order',
  });

  /// Cart total in INR (rupees).
  final double amountInRupees;

  /// e.g. `razorpay`, `upi`, `card`, `cod`
  final String method;

  /// e.g. `razorpay`, `cod`
  final String provider;

  /// Server-generated Razorpay order id (recommended for production).
  final String? orderId;

  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String description;

  /// Razorpay expects amount in the smallest currency unit (paise).
  int get amountInPaise => (amountInRupees * 100).round();

  bool get isCashOnDelivery => provider == 'cod' || method == 'cod';

  PaymentCheckoutRequest copyWith({
    double? amountInRupees,
    String? method,
    String? provider,
    String? orderId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? description,
  }) {
    return PaymentCheckoutRequest(
      amountInRupees: amountInRupees ?? this.amountInRupees,
      method: method ?? this.method,
      provider: provider ?? this.provider,
      orderId: orderId ?? this.orderId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [
        amountInRupees,
        method,
        provider,
        orderId,
        customerName,
        customerEmail,
        customerPhone,
        description,
      ];
}
