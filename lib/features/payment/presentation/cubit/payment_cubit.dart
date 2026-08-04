import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/payment/models/payment_checkout_request.dart';
import '../../../../core/payment/models/payment_result.dart';
import '../../../../core/payment/payment_service.dart';
import '../../../../core/payment/razorpay_order_api.dart';
import '../../../address/data/models/address_model.dart';
import '../../../../core/constants/api_constants.dart';

enum PaymentPhase {
  idle,
  processingPayment,
  completingOrder,
  success,
  failure,
}

class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit({
    required PaymentService paymentService,
    required ApiClient apiClient,
  })  : _paymentService = paymentService,
        _apiClient = apiClient,
        _orderApi = RazorpayOrderApi(apiClient),
        super(const PaymentState()) {
    _paymentService.init();
  }

  final PaymentService _paymentService;
  final ApiClient _apiClient;
  final RazorpayOrderApi _orderApi;

  @override
  Future<void> close() {
    _paymentService.dispose();
    return super.close();
  }

  void reset() {
    emit(const PaymentState());
  }

  /// Runs Razorpay (or skips for COD), then completes checkout on the backend.
  Future<void> payAndCheckout({
    required PaymentCheckoutRequest request,
    required AddressModel address,
  }) async {
    if (state.isProcessing) return;

    debugPrint(
      '[PaymentCubit] payAndCheckout method=${request.method} '
      'amount=₹${request.amountInRupees}',
    );

    PaymentSuccessResult? paymentResult;

    try {
      if (request.isCashOnDelivery) {
        emit(state.copyWith(phase: PaymentPhase.completingOrder));
      } else {
        emit(state.copyWith(phase: PaymentPhase.processingPayment));

        final orderId = await _orderApi.createOrder(request.amountInRupees);
        final checkoutRequest = request.copyWith(orderId: orderId);

        paymentResult = await _paymentService.openCheckout(checkoutRequest);
        debugPrint(
          '[PaymentCubit] Razorpay success paymentId=${paymentResult.paymentId}',
        );

        emit(
          state.copyWith(
            phase: PaymentPhase.completingOrder,
            lastSuccess: paymentResult,
          ),
        );
      }

      final placedOrderId = await _completeCheckout(
        address: address,
        request: request,
        paymentResult: paymentResult,
      );

      emit(
        state.copyWith(
          phase: PaymentPhase.success,
          lastSuccess: paymentResult,
          placedOrderId: placedOrderId,
          error: null,
        ),
      );
      debugPrint(
        '[PaymentCubit] checkout completed successfully '
        'orderId=$placedOrderId',
      );
    } on PaymentCancelledException catch (e) {
      debugPrint('[PaymentCubit] payment cancelled: $e');
      emit(
        state.copyWith(
          phase: PaymentPhase.failure,
          error: e.message,
          failure: PaymentFailureResult(
            message: e.message,
            code: 'USER_CANCELLED',
          ),
        ),
      );
    } on PaymentGatewayException catch (e) {
      debugPrint(
        '[PaymentCubit] payment gateway error: ${e.failure.message} '
        'code=${e.failure.code} raw=${e.failure.raw}',
      );
      emit(
        state.copyWith(
          phase: PaymentPhase.failure,
          error: e.failure.message,
          failure: e.failure,
        ),
      );
    } catch (e, st) {
      debugPrint('[PaymentCubit] unexpected error: $e\n$st');
      emit(
        state.copyWith(
          phase: PaymentPhase.failure,
          error: e.toString(),
          failure: PaymentFailureResult(message: e.toString()),
        ),
      );
    }
  }

  /// Completes checkout and returns the created app order id when available.
  Future<int?> _completeCheckout({
    required AddressModel address,
    required PaymentCheckoutRequest request,
    PaymentSuccessResult? paymentResult,
  }) async {
    final paymentBody = <String, dynamic>{
      'method': request.method,
      'provider': request.provider,
      'amount': request.amountInRupees,
    };

    if (paymentResult != null) {
      paymentBody.addAll({
        'razorpay_payment_id': paymentResult.paymentId,
        'razorpay_order_id': paymentResult.orderId,
        'razorpay_signature': paymentResult.signature,
      });
    }

    final json = await _apiClient.post(
      ApiConstants.checkout,
      body: {
        'payment': paymentBody,
        'shipping_address': {
          'line1': address.addressLine1,
          'line2': address.addressLine2,
          'city': address.city,
          'state': address.state,
          'zip': address.zipCode,
          'country': address.country,
        },
      },
    );

    if (json['success'] == false) {
      throw Exception((json['msg'] as String?) ?? 'Checkout failed');
    }

    final orderId = _extractOrderId(json);
    debugPrint('[PaymentCubit] checkout response orderId=$orderId body=$json');
    return orderId;
  }

  static int? _extractOrderId(Map<String, dynamic> json) {
    int? parse(dynamic value) {
      if (value is int) return value > 0 ? value : null;
      if (value is num) return value.toInt() > 0 ? value.toInt() : null;
      if (value is String) {
        final n = int.tryParse(value);
        return (n != null && n > 0) ? n : null;
      }
      return null;
    }

    int? fromMap(Map<String, dynamic> map) {
      return parse(map['order_id']) ??
          parse(map['sale_id']) ??
          parse(map['transaction_id']) ??
          parse(map['id']);
    }

    final direct = fromMap(json);
    if (direct != null) return direct;

    final data = json['data'];
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final nested = fromMap(map);
      if (nested != null) return nested;
      final order = map['order'];
      if (order is Map) {
        return fromMap(Map<String, dynamic>.from(order));
      }
    }
    if (data is List && data.isNotEmpty && data.first is Map) {
      return fromMap(Map<String, dynamic>.from(data.first as Map));
    }
    return null;
  }
}

class PaymentState extends Equatable {
  const PaymentState({
    this.phase = PaymentPhase.idle,
    this.lastSuccess,
    this.placedOrderId,
    this.failure,
    this.error,
  });

  final PaymentPhase phase;
  final PaymentSuccessResult? lastSuccess;
  final int? placedOrderId;
  final PaymentFailureResult? failure;
  final String? error;

  bool get isProcessing =>
      phase == PaymentPhase.processingPayment ||
      phase == PaymentPhase.completingOrder;

  PaymentState copyWith({
    PaymentPhase? phase,
    PaymentSuccessResult? lastSuccess,
    int? placedOrderId,
    PaymentFailureResult? failure,
    String? error,
    bool clearPlacedOrderId = false,
  }) {
    return PaymentState(
      phase: phase ?? this.phase,
      lastSuccess: lastSuccess ?? this.lastSuccess,
      placedOrderId:
          clearPlacedOrderId ? null : (placedOrderId ?? this.placedOrderId),
      failure: failure,
      error: error,
    );
  }

  @override
  List<Object?> get props =>
      [phase, lastSuccess, placedOrderId, failure, error];
}
