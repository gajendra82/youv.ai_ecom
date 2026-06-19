import 'package:equatable/equatable.dart';

import 'loyalty_transaction_model.dart';

class LoyaltyPointsModel extends Equatable {
  const LoyaltyPointsModel({
    required this.patientId,
    required this.totalPoints,
    required this.pendingRequestPoints,
    required this.availablePoints,
    this.recentTransactions = const [],
  });

  final int patientId;
  final int totalPoints;
  final int pendingRequestPoints;
  final int availablePoints;
  final List<LoyaltyTransactionModel> recentTransactions;

  factory LoyaltyPointsModel.fromJson(Map<String, dynamic> json) {
    final rawTransactions = json['recent_transactions'];
    final transactions = rawTransactions is List
        ? rawTransactions
            .whereType<Map<String, dynamic>>()
            .map(LoyaltyTransactionModel.fromJson)
            .toList()
        : <LoyaltyTransactionModel>[];

    return LoyaltyPointsModel(
      patientId: _parseInt(json['patient_id']),
      totalPoints: _parseInt(json['total_points']),
      pendingRequestPoints: _parseInt(json['pending_request_points']),
      availablePoints: _parseInt(json['available_points']),
      recentTransactions: transactions,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  @override
  List<Object?> get props => [
        patientId,
        totalPoints,
        pendingRequestPoints,
        availablePoints,
        recentTransactions,
      ];
}
