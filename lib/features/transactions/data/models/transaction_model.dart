import 'transaction_payment_model.dart';
import 'transaction_product_model.dart';

class TransactionCustomerModel {
  const TransactionCustomerModel({
    required this.id,
    required this.name,
    required this.mobile,
    required this.patientId,
  });

  final int id;
  final String name;
  final String mobile;
  final String patientId;

  factory TransactionCustomerModel.fromJson(Map<String, dynamic> json) {
    return TransactionCustomerModel(
      id: _parseInt(json['id']),
      name: json['name'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      patientId: json['patient_id']?.toString() ?? '',
    );
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }
}

class TransactionModel {
  const TransactionModel({
    required this.transactionId,
    required this.invoiceNo,
    required this.transactionNo,
    required this.transactionDate,
    required this.location,
    required this.finalTotal,
    required this.totalBeforeTax,
    required this.taxAmount,
    required this.discountAmount,
    required this.paymentStatus,
    required this.status,
    required this.products,
    required this.payments,
  });

  final int transactionId;
  final String invoiceNo;
  final String transactionNo;
  final String transactionDate;
  final String location;
  final double finalTotal;
  final double totalBeforeTax;
  final double taxAmount;
  final double discountAmount;
  final String paymentStatus;
  final String status;
  final List<TransactionProductModel> products;
  final List<TransactionPaymentModel> payments;

  String get formattedDate {
    try {
      final parts = transactionDate.split('-');
      if (parts.length != 3) return transactionDate;
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final month = int.parse(parts[1]);
      return '${months[month - 1]} ${parts[2]}, ${parts[0]}';
    } catch (_) {
      return transactionDate;
    }
  }

  bool get isPaid => paymentStatus.toLowerCase() == 'paid';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['products'];
    final products = rawProducts is List
        ? rawProducts
            .whereType<Map<String, dynamic>>()
            .map(TransactionProductModel.fromJson)
            .toList()
        : <TransactionProductModel>[];

    final rawPayments = json['payments'];
    final payments = rawPayments is List
        ? rawPayments
            .whereType<Map<String, dynamic>>()
            .map(TransactionPaymentModel.fromJson)
            .toList()
        : <TransactionPaymentModel>[];

    return TransactionModel(
      transactionId: _parseInt(json['transaction_id']),
      invoiceNo: json['invoice_no'] as String? ?? '',
      transactionNo: json['transaction_no']?.toString() ?? '',
      transactionDate: json['transaction_date'] as String? ?? '',
      location: json['location'] as String? ?? '',
      finalTotal: _parseDouble(json['final_total']),
      totalBeforeTax: _parseDouble(json['total_before_tax']),
      taxAmount: _parseDouble(json['tax_amount']),
      discountAmount: _parseDouble(json['discount_amount']),
      paymentStatus: json['payment_status'] as String? ?? '',
      status: json['status'] as String? ?? '',
      products: products,
      payments: payments,
    );
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}

class TransactionsResult {
  const TransactionsResult({
    this.customer,
    required this.transactions,
    this.currentPage = 1,
    this.perPage = 15,
    this.total = 0,
    this.lastPage = 1,
  });

  final TransactionCustomerModel? customer;
  final List<TransactionModel> transactions;
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;
}
