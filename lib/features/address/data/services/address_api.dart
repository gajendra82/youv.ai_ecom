import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/address_model.dart';

class AddressApi {
  AddressApi(this._apiClient);

  final ApiClient _apiClient;

  static const _path = ApiConstants.addresses;

  String get _fullUrl => '${ApiConstants.baseUrl}$_path';

  Future<void> _ensureBearerToken() async {
    final token = await _apiClient.getToken();
    if (token == null || token.isEmpty) {
      debugPrint('[AddressAPI] missing Bearer token');
      throw const ApiException(
        'Not authenticated. Please log in again.',
        statusCode: 401,
      );
    }
    final preview = token.length <= 8
        ? '****'
        : '${token.substring(0, 4)}…${token.substring(token.length - 4)}';
    debugPrint('[AddressAPI] Bearer token attached ($preview)');
  }

  /// GET /api/app/address
  Future<List<AddressModel>> getAddresses() async {
    debugPrint('[AddressAPI] GET $_fullUrl');
    await _ensureBearerToken();

    try {
      final json = await _apiClient.get(_path, auth: true);
      debugPrint('[AddressAPI] GET response: $json');

      if (json['success'] == false) {
        throw Exception(
          (json['msg'] as String?) ??
              (json['message'] as String?) ??
              'Failed to load addresses',
        );
      }

      final raw = json['data'];
      if (raw == null) return const [];

      // Accept either a list or a single address object.
      if (raw is List) {
        final addresses = raw
            .whereType<Map>()
            .map((e) => AddressModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false);
        debugPrint('[AddressAPI] loaded ${addresses.length} address(es)');
        return addresses;
      }

      if (raw is Map) {
        final address =
            AddressModel.fromJson(Map<String, dynamic>.from(raw));
        debugPrint('[AddressAPI] loaded 1 address');
        return [address];
      }

      debugPrint('[AddressAPI] unexpected data format: $raw');
      return const [];
    } catch (e, st) {
      debugPrint('[AddressAPI] GET failed: $e');
      debugPrint('[AddressAPI] stack: $st');
      rethrow;
    }
  }

  /// POST /api/app/address
  Future<AddressModel> createAddress(AddressModel address) async {
    final body = address.toCreateJson();

    debugPrint('[AddressAPI] POST $_fullUrl');
    debugPrint('[AddressAPI] payload: $body');
    await _ensureBearerToken();

    try {
      final json = await _apiClient.post(_path, body: body, auth: true);
      debugPrint('[AddressAPI] POST response: $json');

      final ok = json['success'] != false &&
          json['status'] != false &&
          json['status'] != 'error';

      if (!ok) {
        final message = (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Failed to save address';
        debugPrint('[AddressAPI] error: $message');
        throw Exception(message);
      }

      debugPrint('[AddressAPI] success: ${json['message'] ?? json['msg']}');

      final data = json['data'];
      if (data is Map) {
        return AddressModel.fromJson(Map<String, dynamic>.from(data));
      }

      return address;
    } catch (e, st) {
      debugPrint('[AddressAPI] POST failed: $e');
      debugPrint('[AddressAPI] stack: $st');
      rethrow;
    }
  }
}
