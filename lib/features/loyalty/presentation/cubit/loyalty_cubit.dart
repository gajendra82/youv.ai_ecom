import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/loyalty_points_model.dart';
import '../../data/services/loyalty_api.dart';

class LoyaltyCubit extends Cubit<LoyaltyState> {
  LoyaltyCubit({required ApiClient apiClient})
      : _loyaltyApi = LoyaltyApi(apiClient),
        super(const LoyaltyState());

  final LoyaltyApi _loyaltyApi;

  Future<void> loadLoyaltyPoints({
    required String patientId,
    String reason = 'manual',
  }) async {
    if (patientId.isEmpty) {
      debugPrint(
        '[LoyaltyCubit] skip load ($reason): patientId is empty',
      );
      return;
    }

    debugPrint('[LoyaltyCubit] load start ($reason) patientId=$patientId');
    emit(state.copyWith(loading: true, clearError: true));

    try {
      final points = await _loyaltyApi.getLoyaltyPoints(patientId);
      emit(state.copyWith(
        loading: false,
        points: points,
        clearError: true,
      ));
      debugPrint(
        '[LoyaltyCubit] load success ($reason): '
        'available=${points.availablePoints}',
      );
    } catch (e) {
      debugPrint('[LoyaltyCubit] load failed ($reason): $e');
      emit(state.copyWith(
        loading: false,
        error: 'Could not load loyalty points. Check your connection.',
      ));
    }
  }

  void clearLoyaltyPoints() {
    debugPrint('[LoyaltyCubit] clearing cached loyalty points');
    emit(const LoyaltyState());
  }
}

class LoyaltyState extends Equatable {
  const LoyaltyState({
    this.points,
    this.loading = false,
    this.error,
  });

  final LoyaltyPointsModel? points;
  final bool loading;
  final String? error;

  LoyaltyState copyWith({
    LoyaltyPointsModel? points,
    bool? loading,
    String? error,
    bool clearError = false,
    bool clearPoints = false,
  }) {
    return LoyaltyState(
      points: clearPoints ? null : (points ?? this.points),
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [points, loading, error];
}
