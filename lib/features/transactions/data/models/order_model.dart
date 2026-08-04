import '../../../../core/utils/network_image_url.dart';

class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.productName,
    required this.category,
    required this.subCategory,
    required this.imageUrl,
    required this.quantity,
    required this.unitPriceIncTax,
    required this.lineTotal,
  });

  final int productId;
  final String productName;
  final String category;
  final String subCategory;
  final String imageUrl;
  final int quantity;
  final double unitPriceIncTax;
  final double lineTotal;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: _parseInt(json['product_id'] ?? json['id']),
      productName: (json['product_name'] as String?)?.trim() ??
          (json['name'] as String?)?.trim() ??
          'Product',
      category: (json['category'] as String?)?.trim() ?? '',
      subCategory: (json['sub_category'] as String?)?.trim() ?? '',
      imageUrl: normalizeNetworkImageUrl(
        (json['image_url'] as String?) ?? (json['image'] as String?),
      ),
      quantity: _parseInt(json['quantity'] ?? json['qty']).clamp(1, 999999),
      unitPriceIncTax: _parseDouble(
        json['unit_price_inc_tax'] ?? json['unit_price'] ?? json['price'],
      ),
      lineTotal: _parseDouble(json['line_total']) > 0
          ? _parseDouble(json['line_total'])
          : _parseDouble(
                json['unit_price_inc_tax'] ?? json['unit_price'] ?? json['price'],
              ) *
              _parseInt(json['quantity'] ?? 1).clamp(1, 999999),
    );
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}

class OrderPaymentModel {
  const OrderPaymentModel({
    required this.method,
    required this.amount,
    required this.status,
  });

  final String method;
  final double amount;
  final String status;

  factory OrderPaymentModel.fromJson(Map<String, dynamic> json) {
    return OrderPaymentModel(
      method: (json['method'] as String?)?.trim() ??
          (json['payment_method'] as String?)?.trim() ??
          '',
      amount: OrderItemModel._parseDouble(json['amount'] ?? json['total']),
      status: (json['status'] as String?)?.trim() ??
          (json['payment_status'] as String?)?.trim() ??
          '',
    );
  }
}

class OrderShippingAddress {
  const OrderShippingAddress({
    this.id,
    required this.label,
    required this.name,
    required this.mobile,
    required this.line1,
    required this.line2,
    required this.city,
    required this.state,
    required this.zipCode,
    required this.country,
    this.landmark = '',
    this.formattedText = '',
  });

  final int? id;
  final String label;
  final String name;
  final String mobile;
  final String line1;
  final String line2;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  final String landmark;
  final String formattedText;

  String get formatted {
    if (formattedText.trim().isNotEmpty) return formattedText.trim();
    final parts = <String>[
      if (name.isNotEmpty) name,
      if (mobile.isNotEmpty) mobile,
      if (line1.isNotEmpty) line1,
      if (line2.isNotEmpty) line2,
      if (landmark.isNotEmpty) landmark,
      [
        if (city.isNotEmpty) city,
        if (state.isNotEmpty) state,
        if (zipCode.isNotEmpty) zipCode,
      ].where((p) => p.isNotEmpty).join(', '),
      if (country.isNotEmpty) country,
    ];
    return parts.where((p) => p.trim().isNotEmpty).join('\n');
  }

  String get labelDisplay {
    if (label.trim().isEmpty) return 'Address';
    final l = label.trim();
    return '${l[0].toUpperCase()}${l.substring(1)}';
  }

  factory OrderShippingAddress.fromJson(Map<String, dynamic> json) {
    return OrderShippingAddress(
      id: OrderItemModel._parseInt(json['id']) == 0
          ? null
          : OrderItemModel._parseInt(json['id']),
      label: (json['label'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ??
          (json['full_name'] as String?)?.trim() ??
          '',
      mobile: (json['mobile'] as String?)?.toString().trim() ??
          (json['phone'] as String?)?.toString().trim() ??
          '',
      line1: (json['address_line_1'] as String?)?.trim() ??
          (json['line1'] as String?)?.trim() ??
          (json['address'] as String?)?.trim() ??
          '',
      line2: (json['address_line_2'] as String?)?.trim() ??
          (json['line2'] as String?)?.trim() ??
          '',
      city: (json['city'] as String?)?.trim() ?? '',
      state: (json['state'] as String?)?.trim() ?? '',
      zipCode: json['zip_code']?.toString() ??
          json['pincode']?.toString() ??
          '',
      country: (json['country'] as String?)?.trim() ?? 'India',
      landmark: (json['landmark'] as String?)?.trim() ?? '',
      formattedText: (json['formatted'] as String?)?.trim() ?? '',
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.transactionId,
    required this.invoiceNo,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.total,
    required this.itemCount,
    required this.items,
    required this.orderDate,
    this.statusLabelText = '',
    this.paymentStatusLabelText = '',
    this.fulfillmentStatus = '',
    this.fulfillmentStatusLabel = '',
    this.isComplete,
    this.payment,
    this.shippingAddress,
    this.shippingAddressText = '',
    this.shippingDetails = '',
    this.shippingStatus = '',
    this.shippingStatusLabelText = '',
    this.shippingCharges = 0,
  });

  final int orderId;
  final int transactionId;
  final String invoiceNo;
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final double total;
  final int itemCount;
  final List<OrderItemModel> items;
  final String orderDate;
  final String statusLabelText;
  final String paymentStatusLabelText;
  final String fulfillmentStatus;
  final String fulfillmentStatusLabel;
  final bool? isComplete;
  final OrderPaymentModel? payment;
  final OrderShippingAddress? shippingAddress;
  final String shippingAddressText;
  final String shippingDetails;
  final String shippingStatus;
  final String shippingStatusLabelText;
  final double shippingCharges;

  String get displayTitle =>
      invoiceNo.isNotEmpty ? invoiceNo : 'Order #$orderId';

  int get detailId => orderId > 0 ? orderId : transactionId;

  bool get hasShippingInfo =>
      (shippingAddress != null &&
          shippingAddress!.formatted.trim().isNotEmpty) ||
      shippingAddressText.trim().isNotEmpty ||
      shippingDetails.trim().isNotEmpty ||
      shippingStatus.trim().isNotEmpty;

  String get shippingAddressDisplay {
    if (shippingAddress != null &&
        shippingAddress!.formatted.trim().isNotEmpty) {
      return shippingAddress!.formatted;
    }
    return shippingAddressText.trim();
  }

  String get shippingStatusLabel {
    if (shippingStatusLabelText.trim().isNotEmpty) {
      return shippingStatusLabelText.trim();
    }
    final s = shippingStatus.trim();
    if (s.isEmpty) return 'Pending';
    return '${s[0].toUpperCase()}${s.substring(1)}';
  }

  bool get isCompleted {
    if (isComplete != null) return isComplete!;
    final s = status.toLowerCase().trim();
    final ship = shippingStatus.toLowerCase().trim();
    final fulfill = fulfillmentStatus.toLowerCase().trim();
    return s == 'completed' ||
        s == 'delivered' ||
        s == 'final' ||
        ship == 'delivered' ||
        fulfill == 'completed' ||
        fulfill == 'delivered';
  }

  String get statusLabel {
    if (statusLabelText.trim().isNotEmpty) return statusLabelText.trim();
    if (fulfillmentStatusLabel.trim().isNotEmpty) {
      return fulfillmentStatusLabel.trim();
    }
    if (status.trim().isNotEmpty) {
      final s = status.trim();
      return '${s[0].toUpperCase()}${s.substring(1)}';
    }
    return 'Placed';
  }

  String get paymentStatusLabel {
    if (paymentStatusLabelText.trim().isNotEmpty) {
      return paymentStatusLabelText.trim();
    }
    final p = paymentStatus.trim();
    if (p.isEmpty) return '';
    return '${p[0].toUpperCase()}${p.substring(1)}';
  }

  String get paymentModeLabel {
    final method = (payment?.method.isNotEmpty == true
            ? payment!.method
            : paymentMethod)
        .trim();
    if (method.isEmpty) {
      if (shippingDetails.trim().isNotEmpty) return shippingDetails.trim();
      return 'Not available';
    }
    final lower = method.toLowerCase();
    if (lower == 'cod' || lower.contains('cash')) return 'Cash on Delivery';
    return method.toUpperCase();
  }

  String get formattedDate {
    final raw = orderDate.trim();
    if (raw.isEmpty) return '';
    try {
      final normalized = raw.contains('T') ? raw : raw.replaceFirst(' ', 'T');
      final dt = DateTime.tryParse(normalized)?.toLocal();
      if (dt != null) {
        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
        ];
        return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
      }
    } catch (_) {}
    return raw;
  }

  List<OrderStatusStep> get statusSteps {
    final paid = paymentStatus.toLowerCase() == 'paid' ||
        payment?.status.toLowerCase() == 'paid';
    final ship = shippingStatus.toLowerCase().trim();
    final shipped = ship == 'shipped' ||
        ship == 'out_for_delivery' ||
        ship == 'in_transit';
    final delivered = ship == 'delivered' || isCompleted;

    return [
      OrderStatusStep(
        label: 'Order placed',
        subtitle: formattedDate,
        done: true,
      ),
      OrderStatusStep(
        label: paid ? 'Payment received' : (paymentStatusLabel.isNotEmpty
            ? paymentStatusLabel
            : 'Payment pending'),
        subtitle: paymentModeLabel,
        done: paid || paymentMethod.isNotEmpty || shippingDetails.isNotEmpty,
      ),
      OrderStatusStep(
        label: delivered
            ? 'Delivered'
            : (shipped ? 'Shipped' : 'Shipping'),
        subtitle: shippingStatus.trim().isNotEmpty
            ? shippingStatusLabel
            : (shippingDetails.isNotEmpty ? shippingDetails : statusLabel),
        done: shipped || delivered,
      ),
      OrderStatusStep(
        label: delivered ? 'Order completed' : 'Processing',
        subtitle: statusLabel,
        done: delivered,
      ),
    ];
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['products'];
    final items = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <OrderItemModel>[];

    OrderPaymentModel? payment;
    final rawPayment = json['payment'];
    if (rawPayment is Map) {
      payment = OrderPaymentModel.fromJson(
        Map<String, dynamic>.from(rawPayment),
      );
    }

    final nestedShipping =
        json['shipping'] is Map ? Map<String, dynamic>.from(json['shipping'] as Map) : null;

    OrderShippingAddress? shippingAddress;
    final rawAddress = json['shipping_address'] ??
        nestedShipping?['address'] ??
        json['address'];
    if (rawAddress is Map) {
      shippingAddress = OrderShippingAddress.fromJson(
        Map<String, dynamic>.from(rawAddress),
      );
    }

    final shippingAddressText = (json['shipping_address_text'] as String?)
            ?.trim() ??
        (nestedShipping?['address_text'] as String?)?.trim() ??
        '';

    final shippingDetails = (json['shipping_details'] as String?)?.trim() ??
        (nestedShipping?['details'] as String?)?.trim() ??
        '';

    final shippingStatusRaw = json['shipping_status']?.toString().trim() ??
        nestedShipping?['status']?.toString().trim() ??
        '';
    final shippingStatus =
        shippingStatusRaw == 'null' ? '' : shippingStatusRaw;

    final shippingStatusLabelRaw =
        json['shipping_status_label']?.toString().trim() ?? '';
    final shippingStatusLabelText =
        shippingStatusLabelRaw == 'null' ? '' : shippingStatusLabelRaw;

    final shippingCharges = OrderItemModel._parseDouble(
      json['shipping_charges'] ?? nestedShipping?['charges'],
    );

    bool? isComplete;
    final rawComplete = json['is_complete'];
    if (rawComplete is bool) {
      isComplete = rawComplete;
    } else if (rawComplete != null) {
      final v = rawComplete.toString().toLowerCase();
      if (v == '1' || v == 'true') isComplete = true;
      if (v == '0' || v == 'false') isComplete = false;
    }

    final itemCount = OrderItemModel._parseInt(json['item_count']);
    return OrderModel(
      orderId: OrderItemModel._parseInt(json['order_id'] ?? json['id']),
      transactionId: OrderItemModel._parseInt(json['transaction_id']),
      invoiceNo: json['invoice_no']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      statusLabelText: json['status_label']?.toString().trim() ?? '',
      paymentStatus: json['payment_status']?.toString() ?? '',
      paymentStatusLabelText:
          json['payment_status_label']?.toString().trim() ?? '',
      paymentMethod: json['payment_method']?.toString() ??
          payment?.method ??
          '',
      fulfillmentStatus: json['fulfillment_status']?.toString().trim() ?? '',
      fulfillmentStatusLabel:
          json['fulfillment_status_label']?.toString().trim() ?? '',
      isComplete: isComplete,
      total: OrderItemModel._parseDouble(
        json['total'] ?? json['final_total'] ?? json['amount'],
      ),
      itemCount: itemCount > 0
          ? itemCount
          : items.fold<int>(0, (s, i) => s + i.quantity),
      items: items,
      orderDate: json['order_date']?.toString() ??
          json['created_at']?.toString() ??
          json['transaction_date']?.toString() ??
          '',
      payment: payment,
      shippingAddress: shippingAddress,
      shippingAddressText: shippingAddressText,
      shippingDetails: shippingDetails,
      shippingStatus: shippingStatus,
      shippingStatusLabelText: shippingStatusLabelText,
      shippingCharges: shippingCharges,
    );
  }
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
