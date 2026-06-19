class TransactionPaymentModel {
  const TransactionPaymentModel({
    required this.amount,
    required this.method,
    required this.paidOn,
    required this.paymentRefNo,
  });

  final double amount;
  final String method;
  final String paidOn;
  final String paymentRefNo;

  factory TransactionPaymentModel.fromJson(Map<String, dynamic> json) {
    return TransactionPaymentModel(
      amount: _parseDouble(json['amount']),
      method: json['method'] as String? ?? '',
      paidOn: json['paid_on'] as String? ?? '',
      paymentRefNo: json['payment_ref_no'] as String? ?? '',
    );
  }

  static double _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}
