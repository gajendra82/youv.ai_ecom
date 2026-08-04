import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/navigation/shell_navigation.dart';
import '../../../../core/payment/models/payment_checkout_request.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../payment/presentation/cubit/payment_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../address/data/models/address_model.dart';
import '../../../address/presentation/cubit/address_cubit.dart';
import '../../../address/presentation/widgets/add_address_sheet.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../transactions/presentation/cubit/order_cubit.dart';
import '../../../transactions/presentation/cubit/transaction_cubit.dart';
import '../../../transactions/presentation/pages/order_details_page.dart';
import '../../../transactions/presentation/pages/transaction_history_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _step = 0;

  /// `razorpay` | `cod`
  String _selectedPayment = 'razorpay';

  bool get _isCod => _selectedPayment == 'cod';

  String get _paymentMethod => _isCod ? 'cod' : 'razorpay';
  String get _paymentProvider => _isCod ? 'cod' : 'razorpay';
  String get _paymentLabel =>
      _isCod ? 'Cash on Delivery' : 'Razorpay';

  String get _stepTitle => switch (_step) {
        0 => 'Delivery Address',
        1 => 'Payment Method',
        _ => 'Review Order',
      };

  void _goToNextStep() {
    if (_step == 0) {
      final hasAddress =
          context.read<AddressCubit>().state.selectedAddress != null;
      if (!hasAddress) return;
      setState(() {
        // If Razorpay isn't configured, default to COD so checkout still works.
        if (!AppConfig.hasRazorpayKey) {
          _selectedPayment = 'cod';
        }
        _step = 1;
      });
    } else if (_step == 1) {
      setState(() => _step = 2);
    }
  }

  void _goToPreviousStep() {
    if (_step > 0) setState(() => _step--);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AddressCubit>().loadAddresses();
    });
  }

  Future<void> _openAddAddressSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddAddressSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = context.select((CartCubit cubit) => cubit.state.orderTotal);

    return BlocListener<PaymentCubit, PaymentState>(
      listenWhen: (prev, curr) => prev.phase != curr.phase,
      listener: (context, paymentState) {
        if (paymentState.phase == PaymentPhase.success) {
          final addr = context.read<AddressCubit>().state.selectedAddress;
          if (addr == null) return;

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _isCod
                    ? 'Order placed! Pay cash on delivery.'
                    : paymentState.lastSuccess != null
                        ? 'Payment successful! Order placed.'
                        : 'Order placed successfully!',
              ),
              backgroundColor: AppColors.deepBrick,
            ),
          );

          context.read<CartCubit>().clear();
          context.read<OrderCubit>().loadOrders(reason: 'checkout-success');
          context.read<OrderCubit>().loadRecentOrders(reason: 'checkout-success');
          context.read<TransactionCubit>().loadTransactions(
                reason: 'checkout-success',
              );

          final placedOrderId = paymentState.placedOrderId;
          context.read<PaymentCubit>().reset();

          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (ctx, a1, a2) => _OrderConfirmedPage(
                total: total,
                address: addr,
                paymentMode: _paymentLabel,
                isCod: _isCod,
                orderId: placedOrderId,
              ),
              transitionsBuilder: (ctx, anim, a2, child) =>
                  FadeTransition(opacity: anim, child: child),
              transitionDuration: const Duration(milliseconds: 400),
            ),
          );
        } else if (paymentState.phase == PaymentPhase.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                paymentState.error ?? 'Payment failed. Please try again.',
              ),
              backgroundColor: Colors.red.shade700,
              action: SnackBarAction(
                label: 'Retry',
                textColor: Colors.white,
                onPressed: () => _startPayment(context, total),
              ),
            ),
          );
        }
      },
      child: Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkMaroon,
        elevation: 0,
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _goToPreviousStep,
              )
            : null,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CheckoutProgress(currentStep: _step),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              _stepTitle,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.darkMaroon,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(child: _buildStepContent(total)),
          _buildBottomBar(total),
        ],
      ),
      ),
    );
  }

  Widget _buildStepContent(double total) {
    return switch (_step) {
      0 => _buildAddressStep(),
      1 => _PaymentMethodStep(
          selected: _selectedPayment,
          onSelect: (value) => setState(() => _selectedPayment = value),
        ),
      _ => _ConfirmStep(
          total: total,
          paymentLabel: _paymentLabel,
          isCod: _isCod,
        ),
    };
  }

  Widget _buildBottomBar(double total) {
    return BlocBuilder<AddressCubit, AddressState>(
      builder: (context, addressState) {
        return BlocBuilder<PaymentCubit, PaymentState>(
          builder: (context, paymentState) {
            final canContinueAddress = addressState.addresses.isNotEmpty;
            final isReviewStep = _step == 2;
            final isProcessing = paymentState.isProcessing;
            final canContinuePayment = _isCod || AppConfig.hasRazorpayKey;
            final canPlaceOrder = canContinueAddress &&
                !isProcessing &&
                (_isCod || AppConfig.hasRazorpayKey);

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepBrick.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(58),
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: switch (_step) {
                    0 => canContinueAddress && !isProcessing
                        ? _goToNextStep
                        : null,
                    1 => canContinuePayment && !isProcessing
                        ? _goToNextStep
                        : null,
                    _ => canPlaceOrder
                        ? () => _startPayment(context, total)
                        : null,
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isProcessing && isReviewStep) ...[
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ] else ...[
                        Icon(
                          isReviewStep
                              ? (_isCod
                                  ? Icons.local_shipping_outlined
                                  : Icons.lock_outline_rounded)
                              : Icons.arrow_forward_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        switch (_step) {
                          0 => 'Continue to Payment',
                          1 => 'Continue to Review',
                          _ => _isCod ? 'Place Order' : 'Pay Now',
                        },
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      if (isReviewStep) ...[
                        const SizedBox(width: 8),
                        const Text(
                          '•',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '₹ ${total.toStringAsFixed(0)}',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAddressStep() {
    return BlocBuilder<AddressCubit, AddressState>(
      builder: (context, addressState) {
        if (addressState.loading && addressState.addresses.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final addresses = addressState.addresses;
        final selectedIndex = addressState.selectedIndex;

        if (addresses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_off_outlined,
                  size: 70,
                  color: AppColors.subText.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 16),
                Text(
                  'No Address Added',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkMaroon,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  addressState.error ??
                      'Add a delivery address to continue checkout',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.subText,
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: addressState.saving
                      ? null
                      : () => _openAddAddressSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      addressState.saving ? 'Saving...' : 'Add Address',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            ...addresses.asMap().entries.map((entry) {
              final i = entry.key;
              final addr = entry.value;
              final selected = i == selectedIndex;
              return GestureDetector(
                onTap: () =>
                    context.read<AddressCubit>().selectAddress(i),
                child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: selected
                            ? LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.mauveLight,
                                  AppColors.mauveLight.withValues(alpha: 0.5),
                                ],
                              )
                            : null,
                        color: selected ? null : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.deepBrick
                              : AppColors.border,
                          width: selected ? 1.5 : 0.8,
                        ),
                        boxShadow: selected
                            ? [
                                BoxShadow(
                                  color: AppColors.deepBrick.withValues(
                                    alpha: 0.1,
                                  ),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? AppColors.deepBrick
                                    : AppColors.subText,
                                width: 2,
                              ),
                              color: selected
                                  ? AppColors.deepBrick
                                  : Colors.transparent,
                            ),
                            child: selected
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: selected
                                            ? AppColors.brandGradient
                                            : null,
                                        color: selected
                                            ? null
                                            : AppColors.border,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        addr.label,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.subText,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      addr.name,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  addr.line1,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColors.subText,
                                  ),
                                ),
                                Text(
                                  '${addr.city}, ${addr.state} – ${addr.pincode}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColors.subText,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.phone_outlined,
                                      size: 12,
                                      color: AppColors.subText,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      addr.phone,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.subText,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                // Add new address
                GestureDetector(
                  onTap: addressState.saving
                      ? null
                      : () => _openAddAddressSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.deepBrick.withValues(alpha: 0.4),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Add New Address',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepBrick,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      }

  Future<void> _startPayment(BuildContext context, double total) async {
    final addr = context.read<AddressCubit>().state.selectedAddress;
    if (addr == null) return;

    if (!_isCod && !AppConfig.hasRazorpayKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Razorpay is not configured. Choose Cash on Delivery or add RAZORPAY_KEY_ID to .env.',
          ),
        ),
      );
      return;
    }

    final auth = context.read<AuthCubit>().state;

    final request = PaymentCheckoutRequest(
      amountInRupees: total,
      method: _paymentMethod,
      provider: _paymentProvider,
      customerName: auth.name,
      customerEmail: auth.email,
      customerPhone: auth.phone,
      description: _isCod ? 'YouV.AI COD Order' : 'YouV.AI Order',
    );

    await context.read<PaymentCubit>().payAndCheckout(
          request: request,
          address: addr,
        );
  }
}

// ─── Checkout Progress ───────────────────────────────────────────────────────

class _CheckoutProgress extends StatelessWidget {
  const _CheckoutProgress({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _StepDot(
            number: 1,
            active: currentStep == 0,
            completed: currentStep > 0,
            label: 'Address',
          ),
          _StepConnector(filled: currentStep > 0),
          _StepDot(
            number: 2,
            active: currentStep == 1,
            completed: currentStep > 1,
            label: 'Payment',
          ),
          _StepConnector(filled: currentStep > 1),
          _StepDot(
            number: 3,
            active: currentStep == 2,
            completed: false,
            label: 'Confirm',
          ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.number,
    required this.active,
    required this.completed,
    required this.label,
  });

  final int number;
  final bool active;
  final bool completed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = active || completed;
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: isHighlighted ? AppColors.brandGradient : null,
            color: isHighlighted ? null : AppColors.border,
            shape: BoxShape.circle,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.deepBrick.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: completed && !active
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : Text(
                    '$number',
                    style: GoogleFonts.poppins(
                      color: isHighlighted ? Colors.white : AppColors.subText,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? AppColors.deepBrick : AppColors.subText,
          ),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  const _StepConnector({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          gradient: filled ? AppColors.brandGradient : null,
          color: filled ? null : AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

// ─── Payment Step (Razorpay only) ─────────────────────────────────────────────

class _PaymentMethodStep extends StatelessWidget {
  const _PaymentMethodStep({
    required this.selected,
    required this.onSelect,
  });

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final hasKey = AppConfig.hasRazorpayKey;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        Text(
          'Select payment method',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.darkMaroon,
          ),
        ),
        const SizedBox(height: 14),
        _PaymentOptionTile(
          value: 'razorpay',
          selected: selected == 'razorpay',
          enabled: hasKey,
          icon: Icons.payment_rounded,
          title: 'Razorpay',
          subtitle: 'Pay with UPI, cards, netbanking, or wallets',
          onTap: () => onSelect('razorpay'),
        ),
        const SizedBox(height: 12),
        _PaymentOptionTile(
          value: 'cod',
          selected: selected == 'cod',
          enabled: true,
          icon: Icons.payments_outlined,
          title: 'Cash on Delivery',
          subtitle: 'Pay cash when your order arrives',
          onTap: () => onSelect('cod'),
        ),
        if (!hasKey) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: Colors.orange.shade800, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selected == 'cod'
                        ? 'Online payment is unavailable. You can continue with Cash on Delivery.'
                        : 'Razorpay Key ID is missing. Choose Cash on Delivery, or add RAZORPAY_KEY_ID to .env and restart.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.orange.shade900,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (selected == 'cod') ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  color: AppColors.deepBrick,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No online payment needed. Your order will be confirmed and you can pay in cash at delivery.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.text,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.value,
    required this.selected,
    required this.enabled,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String value;
  final bool selected;
  final bool enabled;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = selected && enabled;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: active
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.mauveLight,
                      AppColors.mauveLight.withValues(alpha: 0.5),
                    ],
                  )
                : null,
            color: active ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? AppColors.deepBrick : AppColors.border,
              width: active ? 1.5 : 0.8,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.deepBrick.withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Icon(icon, color: AppColors.deepBrick),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.subText,
                      ),
                    ),
                    if (!enabled) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Currently unavailable',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange.shade800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? AppColors.deepBrick : Colors.transparent,
                  border: Border.all(
                    color: active ? AppColors.deepBrick : AppColors.subText,
                    width: 1.5,
                  ),
                ),
                child: active
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Confirm Step ─────────────────────────────────────────────────────────────

class _ConfirmStep extends StatelessWidget {
  const _ConfirmStep({
    required this.total,
    required this.paymentLabel,
    required this.isCod,
  });

  final double total;
  final String paymentLabel;
  final bool isCod;

  @override
  Widget build(BuildContext context) {
    final addr = context.watch<AddressCubit>().state.selectedAddress;
    final cartItems = context.watch<CartCubit>().state.items;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _ReviewCard(
          title: 'Deliver to',
          child: addr == null
              ? Text('No address selected', style: GoogleFonts.poppins())
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${addr.label} · ${addr.name}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      addr.formattedSingleLine,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.subText,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        _ReviewCard(
          title: 'Payment',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                paymentLabel,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              if (isCod) ...[
                const SizedBox(height: 4),
                Text(
                  'Pay in cash when the order is delivered.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _ReviewCard(
          title: 'Order summary',
          child: Column(
            children: [
              ...cartItems.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.product.title} × ${item.quantity}',
                          style: GoogleFonts.poppins(fontSize: 13),
                        ),
                      ),
                      Text(
                        '₹${(item.product.price * item.quantity).toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 20),
              Row(
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '₹${total.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AppColors.deepBrick,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.subText,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

// ─── Order Confirmed Page ─────────────────────────────────────────────────────

class _OrderConfirmedPage extends StatefulWidget {
  const _OrderConfirmedPage({
    required this.total,
    required this.address,
    required this.paymentMode,
    this.isCod = false,
    this.orderId,
  });

  final double total;
  final AddressModel address;
  final String paymentMode;
  final bool isCod;
  final int? orderId;

  @override
  State<_OrderConfirmedPage> createState() => _OrderConfirmedPageState();
}

class _OrderConfirmedPageState extends State<_OrderConfirmedPage>
    with TickerProviderStateMixin {
  late final AnimationController _checkController;
  late final AnimationController _contentController;
  late final AnimationController _confettiController;
  late final Animation<double> _checkScale;
  late final Animation<double> _contentSlide;
  late final Animation<double> _contentFade;
  int? _resolvedOrderId;
  bool _openingDetails = false;

  @override
  void initState() {
    super.initState();
    _resolvedOrderId = widget.orderId;

    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _checkScale = CurvedAnimation(
      parent: _checkController,
      curve: Curves.elasticOut,
    );

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _contentSlide = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutCubic),
    );
    _contentFade = CurvedAnimation(
      parent: _contentController,
      curve: Curves.easeIn,
    );

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _checkController.forward().then((_) {
      _contentController.forward();
      _confettiController.forward();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _resolveOrderId();
    });
  }

  Future<void> _resolveOrderId() async {
    if (!mounted) return;
    if ((_resolvedOrderId ?? 0) > 0) return;

    final cubit = context.read<OrderCubit>();
    await cubit.loadRecentOrders(reason: 'order-confirmed');
    if (!mounted) return;

    var id = 0;
    final recent = cubit.state.recentOrders;
    if (recent.isNotEmpty) {
      id = recent.first.detailId;
    } else {
      await cubit.loadOrders(reason: 'order-confirmed-fallback');
      if (!mounted) return;
      final all = cubit.state.orders;
      if (all.isNotEmpty) id = all.first.detailId;
    }

    if (id > 0) {
      setState(() => _resolvedOrderId = id);
    }
  }

  Future<void> _openOrderDetails() async {
    if (_openingDetails) return;
    setState(() => _openingDetails = true);
    try {
      var id = _resolvedOrderId ?? widget.orderId ?? 0;
      if (id <= 0) {
        await _resolveOrderId();
        id = _resolvedOrderId ?? 0;
      }

      if (!mounted) return;
      if (id > 0) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OrderDetailsPage(orderId: id),
          ),
        );
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => const TransactionHistoryPage(
            openLatestOnLoad: true,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingDetails = false);
    }
  }

  void _continueShopping() {
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShellNavigation.goToShop();
    });
  }

  @override
  void dispose() {
    _checkController.dispose();
    _contentController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _checkScale,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.brandGradient,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.deepBrick.withValues(alpha: 0.35),
                              blurRadius: 30,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _contentController,
                      builder: (_, child) => Opacity(
                        opacity: _contentFade.value,
                        child: Transform.translate(
                          offset: Offset(0, _contentSlide.value),
                          child: child,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Order Confirmed!',
                            style: GoogleFonts.poppins(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkMaroon,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.isCod
                                ? 'Your COD order of ₹ ${widget.total.toStringAsFixed(2)}\nhas been placed successfully.'
                                : 'Your order of ₹ ${widget.total.toStringAsFixed(2)}\nhas been placed successfully.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: AppColors.subText,
                              height: 1.4,
                            ),
                          ),
                          if ((_resolvedOrderId ?? 0) > 0) ...[
                            const SizedBox(height: 10),
                            Text(
                              'Order #$_resolvedOrderId',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepBrick,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          // Loyalty points earned
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.mauveLight,
                                  AppColors.mauveLight.withValues(alpha: 0.5),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.mediumRose.withValues(
                                  alpha: 0.4,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.brandGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.star_rounded,
                                    color: Color(0xFFFFD700),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'You earned loyalty points!',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.darkMaroon,
                                        ),
                                      ),
                                      Text(
                                        '+${(widget.total / 10).floor()} pts added to your account',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppColors.deepBrick,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.mauveLight.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.payments_outlined,
                                  color: AppColors.deepBrick,
                                  size: 26,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Payment mode',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.subText,
                                        ),
                                      ),
                                      Text(
                                        widget.paymentMode,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    widget.isCod ? 'Pay on delivery' : 'Paid',
                                    style: GoogleFonts.poppins(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkRose,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.mauveLight.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.local_shipping_outlined,
                                  color: AppColors.deepBrick,
                                  size: 26,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Delivering to',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.subText,
                                        ),
                                      ),
                                      Text(
                                        '${widget.address.line1}, ${widget.address.city}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              side: const BorderSide(color: AppColors.deepBrick),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _openingDetails ? null : _openOrderDetails,
                            child: Text(
                              _openingDetails
                                  ? 'Opening…'
                                  : 'View order details',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepBrick,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              gradient: AppColors.brandGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.deepBrick.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(double.infinity, 54),
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _continueShopping,
                              child: Text(
                                'Continue Shopping',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) => IgnorePointer(
              child: CustomPaint(
                size: MediaQuery.of(context).size,
                painter: _ConfettiPainter(progress: _confettiController.value),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.progress});

  final double progress;
  static final _random = math.Random(42);
  static final List<_ConfettiParticle> _particles = List.generate(
    60,
    (_) => _ConfettiParticle(
      x: _random.nextDouble(),
      speed: 0.3 + _random.nextDouble() * 0.7,
      size: 4 + _random.nextDouble() * 6,
      color: [
        AppColors.darkMaroon,
        AppColors.mediumRose,
        AppColors.lightMauve,
        const Color(0xFF81C784),
        const Color(0xFFBA68C8),
        const Color(0xFFFFB74D),
      ][_random.nextInt(6)],
      drift: (_random.nextDouble() - 0.5) * 0.3,
      rotation: _random.nextDouble() * math.pi * 2,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (final p in _particles) {
      final y = -20 + size.height * progress * p.speed * 1.2;
      final x = size.width * p.x +
          math.sin(progress * 6 + p.rotation) * 30 * p.drift;
      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity * 0.85);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * p.rotation * 3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6,
          ),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.x,
    required this.speed,
    required this.size,
    required this.color,
    required this.drift,
    required this.rotation,
  });

  final double x;
  final double speed;
  final double size;
  final Color color;
  final double drift;
  final double rotation;
}
