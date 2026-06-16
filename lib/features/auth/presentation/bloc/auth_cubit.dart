import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.apiClient}) : super(const AuthState.unknown()) {
    _loadUser();
  }

  final ApiClient apiClient;

  static const _keyName = 'auth_user_name';
  static const _keyEmail = 'auth_user_email';
  static const _keyPhone = 'auth_user_phone';
  static const _keyPatientId = 'auth_patient_id';
  static const _keyDocexaUserMapId = 'auth_docexa_user_map_id';

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = await apiClient.getToken();
    final name = prefs.getString(_keyName);
    final email = prefs.getString(_keyEmail);
    final phone = prefs.getString(_keyPhone);
    final patientId = prefs.getString(_keyPatientId) ?? '';
    final docexaUserMapId = prefs.getInt(_keyDocexaUserMapId) ?? 0;

    if (token != null && name != null && email != null) {
      emit(AuthState.authenticated(
        name: name,
        email: email,
        phone: phone ?? '',
        patientId: patientId,
        docexaUserMapId: docexaUserMapId,
      ));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  /// Register a new user via the API. Returns error message or null on success.
  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      // Split name into first/last
      final parts = name.trim().split(RegExp(r'\s+'));
      final firstName = parts.first;
      final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

      final json = await apiClient.post(
        ApiConstants.register,
        auth: false,
        body: {
          'first_name': firstName,
          'last_name': lastName,
          'username': email.split('@').first,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'mobile': phone,
        },
      );

      if (json['success'] == false) {
        return (json['msg'] as String?) ?? 'Registration failed';
      }

      // Extract token from response – register returns data.api_token
      final token =
          json['token'] as String? ??
          json['api_token'] as String? ??
          (json['data'] is Map
              ? (json['data']['api_token'] as String? ??
                    json['data']['token'] as String?)
              : null);

      if (token != null) {
        await apiClient.saveToken(token);
      }

      await _persistSession(name: name, email: email, phone: phone);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Login with email + password via the API. Returns error message or null.
  Future<String?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final json = await apiClient.post(
        ApiConstants.login,
        auth: false,
        body: {'email': email, 'password': password},
      );

      

      // API returns {"message":"Invalid credentials"} on failure
      if (json['success'] == false ||
          json['message'] == 'Invalid credentials') {
        return (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Invalid email or password';
      }

      // Login returns {"token": "...", "user": {...}}
      final token =
          json['token'] as String? ??
          json['api_token'] as String? ??
          (json['data'] is Map
              ? (json['data']['api_token'] as String? ??
                    json['data']['token'] as String?)
              : null);

      if (token == null) {
        return 'Login succeeded but no token received';
      }

      await apiClient.saveToken(token);

      // Extract user details — login nests under `user`, register under `data.user`
      final name = _extractName(json) ?? email.split('@').first;
      final phone = _extractPhone(json) ?? '';
      final ids = _extractContactIds(json);

      await _persistSession(
        name: name,
        email: email,
        phone: phone,
        patientId: ids.patientId,
        docexaUserMapId: ids.docexaUserMapId,
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Send OTP to the given mobile number via the API. Returns error or null.
Future<String?> sendOtp({
  required String phone,
}) async {
  try {

    final cleanPhone = phone.trim();

    final json = await apiClient.post(
      ApiConstants.sendOtp,
      auth: false,
      body: {
        'mobile': cleanPhone,
      },
    );

    final success =
        json['success'] == true ||
        json['status'] == true;

    if (!success) {
      return (json['msg'] as String?) ??
          (json['message'] as String?) ??
          'Failed to send OTP';
    }

    return null;

  } catch (e) {

    // Preserve actionable server/network errors (DNS, 4xx validation, etc.)
    return e.toString();
  }
}
 
  /// Verify OTP and log in with phone. Returns error message or null on success.
  Future<String?> loginWithPhone({
    required String phone,
    required String otp,
  }) async {
    try {

      final cleanPhone = phone.trim();
      final cleanOtp = otp.trim();

      final json = await apiClient.post(
        ApiConstants.login,
        auth: false,
        body: {
          'mobile': cleanPhone, 
          'otp': cleanOtp,
          },
      );
      

      final success =
      json['success'] == true ||
      json['status'] == true || 
      json['token'] != null;

      if (!success  ) {
        return (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Invalid OTP';
      }

      final token =
          json['token'] as String? ??
          json['api_token'] as String? ??
          (json['data'] is Map
              ? (json['data']['api_token'] as String? ??
                    json['data']['token'] as String?)
              : null);

      if (token == null) {
        return 'Login succeeded but no token received';
      }

      await apiClient.saveToken(token);

      final name = _extractName(json) ?? cleanPhone;
      final email = _extractEmail(json) ?? '';
      final ids = _extractContactIds(json);

      await _persistSession(
        name: name,
        email: email,
        phone: cleanPhone,
        patientId: ids.patientId,
        docexaUserMapId: ids.docexaUserMapId,
      );
      return null;
    } catch (e) {
      // Preserve actionable server/network errors (DNS, 4xx validation, etc.)
      return e.toString();
    }
  }

  /// Update profile locally and sync with API when available.
  Future<String?> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final current = state;
    if (!current.isLoggedIn) return 'Not signed in';

    final parts = name.trim().split(RegExp(r'\s+'));
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    try {
      final json = await apiClient.post(
        ApiConstants.profile,
        body: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email.trim(),
          'mobile': phone.trim(),
        },
      );
      if (json['success'] == false) {
        return (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Could not update profile';
      }
    } catch (_) {
      // Save locally when the server is unreachable.
    }

    await _persistSession(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      patientId: current.patientId,
      docexaUserMapId: current.docexaUserMapId,
    );
    return null;
  }

  Future<void> fetchProfile() async {
    try {
      final json = await apiClient.get(ApiConstants.profile);
      if (json['success'] == false) return;

      final data = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;

      final name = '${data['first_name'] ?? ''} ${data['last_name'] ?? ''}'
          .trim();
      final email = (data['email'] as String?) ?? '';
      final phone =
          (data['mobile'] as String?) ??
          (data['contact_number'] as String?) ??
          '';

      await _persistSession(name: name, email: email, phone: phone);
    } catch (_) {
      // Silently fail – cached data is still valid
    }
  }

  Future<void> logout() async {
    try {
      await apiClient.post(ApiConstants.logout);
    } catch (_) {
      // Server-side logout failed, still clear locally
    }
    await apiClient.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyName);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyPhone);
    await prefs.remove(_keyPatientId);
    await prefs.remove(_keyDocexaUserMapId);

    emit(const AuthState.unauthenticated());
  }

  // ── Helpers ────────────────────────────────────────────────────────

  Future<void> _persistSession({
    required String name,
    required String email,
    required String phone,
    String patientId = '',
    int docexaUserMapId = 0,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name);
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyPhone, phone);
    await prefs.setString(_keyPatientId, patientId);
    await prefs.setInt(_keyDocexaUserMapId, docexaUserMapId);
    emit(AuthState.authenticated(
      name: name,
      email: email,
      phone: phone,
      patientId: patientId,
      docexaUserMapId: docexaUserMapId,
    ));
  }

  /// Extracts patient_id and docexa_user_map_id from the login contact object.
  ({String patientId, int docexaUserMapId}) _extractContactIds(
    Map<String, dynamic> json,
  ) {
    final contact = json['contact'];
    if (contact is Map<String, dynamic>) {
      final pid = contact['patient_id'];
      final did = contact['docexa_user_map_id'];
      return (
        patientId: pid?.toString() ?? '',
        docexaUserMapId: did is int ? did : int.tryParse(did?.toString() ?? '') ?? 0,
      );
    }
    return (patientId: '', docexaUserMapId: 0);
  }

  /// Resolve the user object from various response shapes.
  Map<String, dynamic> _resolveUserData(Map<String, dynamic> json) {
    // Login: {"token":"...","user":{...}}
    if (json['user'] is Map<String, dynamic>) {
      return json['user'] as Map<String, dynamic>;
    }
    // Register: {"data":{"user":{...}}}
    if (json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;
      if (data['user'] is Map<String, dynamic>) {
        return data['user'] as Map<String, dynamic>;
      }
      return data;
    }
    return json;
  }

  String? _extractName(Map<String, dynamic> json) {
    final data = _resolveUserData(json);
    final first = data['first_name'] as String?;
    final last = data['last_name'] as String?;
    if (first != null) return '$first ${last ?? ''}'.trim();
    return data['name'] as String?;
  }

  String? _extractPhone(Map<String, dynamic> json) {
    final data = _resolveUserData(json);
    return (data['mobile'] as String?) ??
        (data['contact_no'] as String?) ??
        (data['contact_number'] as String?);
  }

  String? _extractEmail(Map<String, dynamic> json) {
    final data = _resolveUserData(json);
    return data['email'] as String?;
  }
}

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  const AuthState._({
    required this.status,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.patientId = '',
    this.docexaUserMapId = 0,
  });

  const AuthState.unknown() : this._(status: AuthStatus.unknown);

  const AuthState.authenticated({
    required String name,
    required String email,
    required String phone,
    String patientId = '',
    int docexaUserMapId = 0,
  }) : this._(
         status: AuthStatus.authenticated,
         name: name,
         email: email,
         phone: phone,
         patientId: patientId,
         docexaUserMapId: docexaUserMapId,
       );

  const AuthState.unauthenticated()
    : this._(status: AuthStatus.unauthenticated);

  final AuthStatus status;
  final String name;
  final String email;
  final String phone;
  /// From login response: contact.patient_id
  final String patientId;
  /// From login response: contact.docexa_user_map_id
  final int docexaUserMapId;

  bool get isLoggedIn => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, name, email, phone, patientId, docexaUserMapId];
}
