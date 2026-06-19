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

      await _completeCheckout(
        address: address,
        request: request,
        paymentResult: paymentResult,
      );

      emit(
        state.copyWith(
          phase: PaymentPhase.success,
          lastSuccess: paymentResult,
          error: null,
        ),
      );
      debugPrint('[PaymentCubit] checkout completed successfully');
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

  Future<void> _completeCheckout({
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
  }
}

class PaymentState extends Equatable {
  const PaymentState({
    this.phase = PaymentPhase.idle,
    this.lastSuccess,
    this.failure,
    this.error,
  });

  final PaymentPhase phase;
  final PaymentSuccessResult? lastSuccess;
  final PaymentFailureResult? failure;
  final String? error;

  bool get isProcessing =>
      phase == PaymentPhase.processingPayment ||
      phase == PaymentPhase.completingOrder;

  PaymentState copyWith({
    PaymentPhase? phase,
    PaymentSuccessResult? lastSuccess,
    PaymentFailureResult? failure,
    String? error,
  }) {
    return PaymentState(
      phase: phase ?? this.phase,
      lastSuccess: lastSuccess ?? this.lastSuccess,
      failure: failure,
      error: error,
    );
  }

  @override
  List<Object?> get props => [phase, lastSuccess, failure, error];
}
