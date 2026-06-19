import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auth/presentation/bloc/auth_cubit.dart';
import 'cubit/appointment_cubit.dart';

/// Shared entry point for refreshing the patient appointments list.
void refreshAppointmentsIfAuthenticated(
  BuildContext context, {
  required String reason,
}) {
  final auth = context.read<AuthCubit>().state;
  final cubit = context.read<AppointmentCubit>();

  if (!auth.isLoggedIn) {
    debugPrint(
      '[Appointments] skip refresh ($reason): user is not logged in',
    );
    return;
  }

  if (auth.patientId.isEmpty) {
    debugPrint(
      '[Appointments] skip refresh ($reason): patientId is empty',
    );
    return;
  }

  cubit.loadPatientAppointments(
    patientId: auth.patientId,
    reason: reason,
  );
}
