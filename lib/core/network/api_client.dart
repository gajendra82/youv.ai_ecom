import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/api_constants.dart';

/// Centralized HTTP client that injects the API token into every request.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _tokenKey = 'api_token';

  // ── Token persistence ──────────────────────────────────────────────

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // ── Header builder ─────────────────────────────────────────────────

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ── HTTP helpers ───────────────────────────────────────────────────

  Uri _uri(String path) => Uri.parse('${ApiConstants.baseUrl}$path');

  /// Build a URI against any explicit base URL (for APIs outside the default erp/api base).
  Uri _uriAt(String baseUrl, String path) {
    assert(
      !path.contains('addresses') || !baseUrl.contains('/erp/'),
      'Addresses must not use erp/api base URL',
    );
    return Uri.parse('$baseUrl$path');
  }

  /// GET against an explicit base URL, returning body + HTTP metadata for logging.
  Future<({Map<String, dynamic> body, int statusCode, String url})> getAtWithMeta(
    String baseUrl,
    String path, {
    bool auth = true,
  }) async {
    final uri = _uriAt(baseUrl, path);
    try {
      final response = await _client
          .get(
            uri,
            headers: await _headers(auth: auth),
          )
          .timeout(const Duration(seconds: 20));
      final body = _processResponse(response);
      return (
        body: body,
        statusCode: response.statusCode,
        url: uri.toString(),
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException('Network error. Please check your connection.');
    } on http.ClientException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('failed host lookup') ||
          msg.contains('no address associated with hostname') ||
          msg.contains('name or service not known')) {
        throw const ApiException(
          'Can’t reach the server. Check your internet or try again later.',
        );
      }
      throw ApiException('Network error. Please try again.');
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  /// GET against an explicit base URL (e.g. astheticBaseUrl for /api/v3/ endpoints).
  Future<Map<String, dynamic>> getAt(
    String baseUrl,
    String path, {
    bool auth = true,
  }) async {
    try {
      final response = await _client
          .get(
            _uriAt(baseUrl, path),
            headers: await _headers(auth: auth),
          )
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw const ApiException('Network error. Please check your connection.');
    } on http.ClientException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('failed host lookup') ||
          msg.contains('no address associated with hostname') ||
          msg.contains('name or service not known')) {
        throw const ApiException(
          'Can’t reach the server. Check your internet or try again later.',
        );
      }
      throw ApiException('Network error. Please try again.');
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  /// POST against an explicit base URL.
  Future<Map<String, dynamic>> postAt(
    String baseUrl,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final response = await _client
          .post(
            _uriAt(baseUrl, path),
            headers: await _headers(auth: auth),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw const ApiException('Network error. Please check your connection.');
    } on http.ClientException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('failed host lookup') ||
          msg.contains('no address associated with hostname') ||
          msg.contains('name or service not known')) {
        throw const ApiException(
          'Can’t reach the server. Check your internet or try again later.',
        );
      }
      throw ApiException('Network error. Please try again.');
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  Future<Map<String, dynamic>> get(String path, {bool auth = true}) async {
    try {
      final response = await _client
          .get(
            _uri(path),
            headers: await _headers(auth: auth),
          )
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw const ApiException('Network error. Please check your connection.');
    } on http.ClientException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('failed host lookup') ||
          msg.contains('no address associated with hostname') ||
          msg.contains('name or service not known')) {
        throw const ApiException(
          'Can’t reach the server. Check your internet or try again later.',
        );
      }
      throw ApiException('Network error. Please try again.');
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    try {
      final response = await _client
          .post(
            _uri(path),
            headers: await _headers(auth: auth),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 20));
      return _processResponse(response);
    } on SocketException {
      throw const ApiException('Network error. Please check your connection.');
    } on http.ClientException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('failed host lookup') ||
          msg.contains('no address associated with hostname') ||
          msg.contains('name or service not known')) {
        throw const ApiException(
          'Can’t reach the server. Check your internet or try again later.',
        );
      }
      throw ApiException('Network error. Please try again.');
    } on FormatException {
      throw const ApiException('Invalid server response.');
    }
  }

  Map<String, dynamic> _processResponse(http.Response response) {
    final status = response.statusCode;

    // 204 No Content or genuinely empty body → return empty success envelope
    final body = response.body.trim();
    if (status == 204 || body.isEmpty) {
      return {'success': true, 'data': []};
    }

    // Non-2xx → throw so callers can show an error
    if (status < 200 || status >= 300) {
      String message;
      try {
        final err = jsonDecode(body);
        message = (err is Map ? (err['message'] ?? err['msg'] ?? err['error']) : null)
                ?.toString() ??
            'Server error ($status)';
      } catch (_) {
        message = 'Server error ($status)';
      }
      throw ApiException(message, statusCode: status);
    }

    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    // Wrap list responses in a standard envelope
    return {'success': true, 'data': decoded};
  }

  void dispose() => _client.close();
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
