import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'presentation/bloc/auth_cubit.dart';
import 'presentation/pages/login_page.dart';

/// Returns `true` if the user is already logged in or successfully logs in.
/// Returns `false` if the user cancels the login.
Future<bool> ensureAuthenticated(BuildContext context) async {
  final authState = context.read<AuthCubit>().state;
  if (authState.isLoggedIn) return true;
  return LoginPage.show(context);
}
