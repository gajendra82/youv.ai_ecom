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
    final raw = transactionDate.trim();
    if (raw.isEmpty) return '';
    try {
      // ISO datetime from API
      if (raw.contains('T')) {
        final dt = DateTime.tryParse(raw)?.toLocal();
        if (dt != null) {
          const months = [
            'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
          ];
          return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
        }
      }
      final parts = raw.split('-');
      if (parts.length != 3) return raw;
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      final month = int.parse(parts[1]);
      final day = parts[2].split(RegExp(r'[T\s]')).first;
      return '${months[month - 1]} $day, ${parts[0]}';
    } catch (_) {
      return raw;
    }
  }

  bool get isPaid => paymentStatus.toLowerCase() == 'paid';

  bool get isCompleted {
    final s = status.toLowerCase().trim();
    return isPaid || s == 'final' || s == 'completed' || s == 'delivered';
  }

  String get statusLabel {
    if (status.trim().isNotEmpty) return status;
    if (paymentStatus.trim().isNotEmpty) return paymentStatus;
    return 'Placed';
  }

  String get paymentModeLabel {
    if (payments.isEmpty) return 'Not available';
    final methods = payments
        .map((p) => p.method.trim())
        .where((m) => m.isNotEmpty)
        .map((m) => m[0].toUpperCase() + m.substring(1))
        .toSet()
        .toList();
    if (methods.isEmpty) return 'Not available';
    return methods.join(', ');
  }

  List<OrderStatusStep> get statusSteps {
    final placed = true;
    final paid = isPaid || payments.isNotEmpty;
    final completed = isCompleted;
    return [
      OrderStatusStep(
        label: 'Order placed',
        subtitle: formattedDate,
        done: placed,
      ),
      OrderStatusStep(
        label: 'Payment ${isPaid ? 'received' : 'pending'}',
        subtitle: paymentModeLabel,
        done: paid,
      ),
      OrderStatusStep(
        label: completed ? 'Order completed' : 'Processing',
        subtitle: statusLabel,
        done: completed,
      ),
    ];
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawProducts = json['products'] ?? json['items'] ?? json['cart_items'];
    final products = rawProducts is List
        ? rawProducts
            .whereType<Map>()
            .map((e) => TransactionProductModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList()
        : <TransactionProductModel>[];

    final rawPayments = json['payments'];
    final payments = rawPayments is List
        ? rawPayments
            .whereType<Map>()
            .map((e) => TransactionPaymentModel.fromJson(
                  Map<String, dynamic>.from(e),
                ))
            .toList()
        : <TransactionPaymentModel>[];

    return TransactionModel(
      transactionId: _parseInt(
        json['transaction_id'] ?? json['id'] ?? json['order_id'],
      ),
      invoiceNo: json['invoice_no']?.toString() ??
          json['order_no']?.toString() ??
          '',
      transactionNo: json['transaction_no']?.toString() ??
          json['order_number']?.toString() ??
          '',
      transactionDate: json['transaction_date']?.toString() ??
          json['created_at']?.toString() ??
          json['order_date']?.toString() ??
          '',
      location: json['location']?.toString() ?? '',
      finalTotal: _parseDouble(
        json['final_total'] ?? json['total'] ?? json['amount'],
      ),
      totalBeforeTax: _parseDouble(
        json['total_before_tax'] ?? json['subtotal'],
      ),
      taxAmount: _parseDouble(json['tax_amount'] ?? json['tax']),
      discountAmount: _parseDouble(json['discount_amount'] ?? json['discount']),
      paymentStatus: json['payment_status']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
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

class OrderStatusStep {
  const OrderStatusStep({
    required this.label,
    required this.subtitle,
    required this.done,
  });

  final String label;
  final String subtitle;
  final bool done;
}
