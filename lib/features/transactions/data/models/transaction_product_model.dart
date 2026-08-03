class TransactionProductModel {
  const TransactionProductModel({
    required this.productId,
    required this.productName,
    required this.variationName,
    required this.quantity,
    required this.unitPrice,
    required this.unitPriceIncTax,
    required this.itemTax,
    required this.lineTotal,
  });

  final int productId;
  final String productName;
  final String variationName;
  final int quantity;
  final double unitPrice;
  final double unitPriceIncTax;
  final double itemTax;
  final double lineTotal;

  factory TransactionProductModel.fromJson(Map<String, dynamic> json) {
    final name = (json['product_name'] as String?)?.trim() ??
        (json['name'] as String?)?.trim() ??
        (json['title'] as String?)?.trim() ??
        '';

    final qty = _parseInt(json['quantity'] ?? json['qty']);
    final unit = _parseDouble(
      json['unit_price_inc_tax'] ??
          json['unit_price'] ??
          json['price'] ??
          json['selling_price'],
    );
    final line = _parseDouble(json['line_total']) > 0
        ? _parseDouble(json['line_total'])
        : unit * (qty <= 0 ? 1 : qty);

    return TransactionProductModel(
      productId: _parseInt(json['product_id'] ?? json['id']),
      productName: name.isEmpty ? 'Product' : name,
      variationName: json['variation_name']?.toString() ??
          json['variation']?.toString() ??
          '',
      quantity: qty <= 0 ? 1 : qty,
      unitPrice: _parseDouble(json['unit_price'] ?? json['price']),
      unitPriceIncTax: unit,
      itemTax: _parseDouble(json['item_tax'] ?? json['tax']),
      lineTotal: line,
    );
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    if (v is double) return v.toInt();
    return 0;
  }

  static double _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}
