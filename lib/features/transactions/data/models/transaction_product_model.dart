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
    return TransactionProductModel(
      productId: _parseInt(json['product_id']),
      productName: json['product_name'] as String? ?? '',
      variationName: json['variation_name'] as String? ?? '',
      quantity: _parseInt(json['quantity']),
      unitPrice: _parseDouble(json['unit_price']),
      unitPriceIncTax: _parseDouble(json['unit_price_inc_tax']),
      itemTax: _parseDouble(json['item_tax']),
      lineTotal: _parseDouble(json['line_total']),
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
