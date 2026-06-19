import 'package:equatable/equatable.dart';

/// A single loyalty points ledger entry from `recent_transactions`.
class LoyaltyTransactionModel extends Equatable {
  const LoyaltyTransactionModel({
    required this.description,
    required this.points,
    required this.date,
    required this.isEarned,
  });

  final String description;
  final int points;
  final String date;
  final bool isEarned;

  factory LoyaltyTransactionModel.fromJson(Map<String, dynamic> json) {
    final rawType = json['type']?.toString().toLowerCase() ?? '';
    final isEarned = rawType.contains('earn') ||
        rawType.contains('credit') ||
        rawType.contains('add');

    return LoyaltyTransactionModel(
      description: json['description']?.toString() ??
          json['note']?.toString() ??
          json['title']?.toString() ??
          'Loyalty transaction',
      points: _parseInt(json['points'] ?? json['amount'] ?? json['value']),
      date: json['date']?.toString() ??
          json['created_at']?.toString() ??
          json['transaction_date']?.toString() ??
          '',
      isEarned: rawType.isEmpty
          ? _parseInt(json['points'] ?? json['amount']) >= 0
          : isEarned,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  List<Object?> get props => [description, points, date, isEarned];
}
