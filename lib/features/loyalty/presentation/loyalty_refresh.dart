import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/presentation/bloc/auth_cubit.dart';
import 'cubit/loyalty_cubit.dart';

/// Shared entry point for refreshing loyalty points for the signed-in patient.
void refreshLoyaltyIfAuthenticated(
  BuildContext context, {
  required String reason,
}) {
  final auth = context.read<AuthCubit>().state;
  final cubit = context.read<LoyaltyCubit>();

  if (!auth.isLoggedIn) {
    debugPrint('[Loyalty] skip refresh ($reason): user is not logged in');
    return;
  }

  if (auth.patientId.isEmpty) {
    debugPrint('[Loyalty] skip refresh ($reason): patientId is empty');
    return;
  }

  cubit.loadLoyaltyPoints(
    patientId: auth.patientId,
    reason: reason,
  );
}
