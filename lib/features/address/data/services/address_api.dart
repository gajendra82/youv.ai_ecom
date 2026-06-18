import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../models/address_model.dart';

class AddressApi {
  AddressApi(this._apiClient);

  final ApiClient _apiClient;

  static const _base = ApiConstants.astheticBaseUrl;
  static const _path = ApiConstants.addresses;

  String get _fullUrl => '$_base$_path';

  /// GET https://demo.youv.ai/api/app/addresses
  Future<List<AddressModel>> getAddresses() async {
    debugPrint('[AddressAPI] GET $_fullUrl');

    final json = await _apiClient.getAt(_base, _path);

    if (json['success'] == false) {
      throw Exception(
        (json['msg'] as String?) ??
            (json['message'] as String?) ??
            'Failed to load addresses',
      );
    }

    final raw = json['data'];
    if (raw is! List) {
      debugPrint('[AddressAPI] unexpected list format: $raw');
      return const [];
    }

    final addresses = raw
        .whereType<Map<String, dynamic>>()
        .map(AddressModel.fromJson)
        .toList(growable: false);

    debugPrint('[AddressAPI] loaded ${addresses.length} address(es)');
    return addresses;
  }

  /// POST https://demo.youv.ai/api/app/addresses
  Future<AddressModel> createAddress(AddressModel address) async {
    final body = address.toCreateJson();

    debugPrint('[AddressAPI] POST $_fullUrl');
    debugPrint('[AddressAPI] payload: $body');

    final json = await _apiClient.postAt(_base, _path, body: body);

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

    debugPrint('[AddressAPI] success: ${json['message']}');

    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return AddressModel.fromJson(data);
    }

    return address;
  }
}
