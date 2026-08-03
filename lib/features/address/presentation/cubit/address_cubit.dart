import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../data/models/address_model.dart';
import '../../data/services/address_api.dart';

class AddressCubit extends Cubit<AddressState> {
  AddressCubit({required ApiClient apiClient})
      : _addressApi = AddressApi(apiClient),
        super(const AddressState());

  final AddressApi _addressApi;

  Future<void> loadAddresses() async {
    debugPrint('[AddressCubit] loadAddresses start');
    emit(state.copyWith(loading: true, error: null));
    try {
      final addresses = await _addressApi.getAddresses();
      final defaultIndex = addresses.indexWhere((a) => a.isDefault);
      emit(state.copyWith(
        addresses: addresses,
        loading: false,
        selectedIndex: defaultIndex >= 0 ? defaultIndex : 0,
      ));
      debugPrint('[AddressCubit] loadAddresses success: ${addresses.length}');
    } catch (e) {
      debugPrint('[AddressCubit] loadAddresses failed: $e');
      emit(state.copyWith(
        loading: false,
        error: e.toString(),
      ));
    }
  }

  void selectAddress(int index) {
    if (index < 0 || index >= state.addresses.length) return;
    emit(state.copyWith(selectedIndex: index));
  }

  Future<String?> createAddress(AddressModel address) async {
    debugPrint('[AddressCubit] createAddress label=${address.label}');
    emit(state.copyWith(saving: true, error: null));
    try {
      final saved = await _addressApi.createAddress(address);
      final next = List<AddressModel>.from(state.addresses)..add(saved);
      emit(state.copyWith(
        addresses: next,
        saving: false,
        selectedIndex: next.length - 1,
      ));
      debugPrint(
        '[AddressCubit] createAddress success id=${saved.id} total=${next.length}',
      );
      return null;
    } catch (e) {
      debugPrint('[AddressCubit] createAddress failed: $e');
      emit(state.copyWith(saving: false, error: e.toString()));
      return e.toString();
    }
  }

  void clearAddresses() {
    emit(const AddressState());
  }
}

class AddressState extends Equatable {
  const AddressState({
    this.addresses = const [],
    this.selectedIndex = 0,
    this.loading = false,
    this.saving = false,
    this.error,
  });

  final List<AddressModel> addresses;
  final int selectedIndex;
  final bool loading;
  final bool saving;
  final String? error;

  AddressModel? get selectedAddress {
    if (addresses.isEmpty) return null;
    final index = selectedIndex.clamp(0, addresses.length - 1);
    return addresses[index];
  }

  AddressState copyWith({
    List<AddressModel>? addresses,
    int? selectedIndex,
    bool? loading,
    bool? saving,
    String? error,
    bool clearError = false,
  }) {
    return AddressState(
      addresses: addresses ?? this.addresses,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      loading: loading ?? this.loading,
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props =>
      [addresses, selectedIndex, loading, saving, error];
}
