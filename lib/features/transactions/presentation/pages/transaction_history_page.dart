import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/transaction_payment_model.dart';
import '../../data/models/transaction_product_model.dart';
import '../cubit/transaction_cubit.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TransactionCubit>().loadTransactions(
            reason: 'history-open',
          );
    });
  }

  void _retry() {
    context.read<TransactionCubit>().loadTransactions(reason: 'retry');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Order History', style: YouvText.subtitle(context)),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
      ),
      body: BlocBuilder<TransactionCubit, TransactionState>(
        builder: (context, state) {
          if (state.loading && state.transactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null && state.transactions.isEmpty) {
            return _ErrorView(message: state.error!, onRetry: _retry);
          }

          if (state.transactions.isEmpty) {
            return _EmptyView(onRetry: _retry);
          }

          return RefreshIndicator(
            onRefresh: () => context.read<TransactionCubit>().loadTransactions(
                  reason: 'pull-refresh',
                ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                if (state.customer != null) ...[
                  _CustomerHeader(customer: state.customer!),
                  const SizedBox(height: 16),
                ],
                if (state.total > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${state.total} order${state.total == 1 ? '' : 's'}',
                      style: YouvText.meta(context)?.copyWith(
                        color: AppColors.subText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ...state.transactions.map(
                  (tx) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TransactionCard(transaction: tx),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CustomerHeader extends StatelessWidget {
  const _CustomerHeader({required this.customer});

  final TransactionCustomerModel customer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: YouvSurfaces.inset(radius: YouvRadii.l),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(YouvRadii.s),
              border: Border.all(color: AppColors.hairline),
            ),
            child: const Icon(Icons.person_outline, color: AppColors.text),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.name, style: YouvText.subtitle(context)),
                if (customer.mobile.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(customer.mobile, style: YouvText.meta(context)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({required this.transaction});

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: YouvSurfaces.card(radius: YouvRadii.l),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.invoiceNo.isNotEmpty
                          ? transaction.invoiceNo
                          : 'Order #${transaction.transactionId}',
                      style: YouvText.subtitle(context)?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${transaction.formattedDate}'
                      '${transaction.location.isNotEmpty ? ' · ${transaction.location}' : ''}',
                      style: YouvText.meta(context),
                    ),
                  ],
                ),
              ),
              _StatusChip(
                label: transaction.paymentStatus,
                isPaid: transaction.isPaid,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '₹${transaction.finalTotal.toStringAsFixed(2)}',
                style: YouvText.subtitle(context)?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (transaction.discountAmount > 0)
                Text(
                  'Discount ₹${transaction.discountAmount.toStringAsFixed(2)}',
                  style: YouvText.meta(context)?.copyWith(
                    color: AppColors.subText,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          if (transaction.products.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'Products',
              style: YouvText.meta(context)?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.subText,
              ),
            ),
            const SizedBox(height: 8),
            ...transaction.products.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ProductRow(product: p),
              ),
            ),
          ],
          if (transaction.payments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Payment',
              style: YouvText.meta(context)?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.subText,
              ),
            ),
            const SizedBox(height: 8),
            ...transaction.payments.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _PaymentRow(payment: p),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({required this.product});

  final TransactionProductModel product;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.productName,
                style: YouvText.meta(context)?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (product.variationName.isNotEmpty)
                Text(
                  product.variationName,
                  style: YouvText.meta(context)?.copyWith(
                    color: AppColors.subText,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '×${product.quantity}',
          style: YouvText.meta(context),
        ),
        const SizedBox(width: 12),
        Text(
          '₹${product.lineTotal.toStringAsFixed(2)}',
          style: YouvText.meta(context)?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final TransactionPaymentModel payment;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.payments_outlined,
          size: 16,
          color: AppColors.subText,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${payment.method.toUpperCase()}'
            '${payment.paymentRefNo.isNotEmpty ? ' · ${payment.paymentRefNo}' : ''}'
            '${payment.paidOn.isNotEmpty ? ' · ${payment.paidOn}' : ''}',
            style: YouvText.meta(context),
          ),
        ),
        Text(
          '₹${payment.amount.toStringAsFixed(2)}',
          style: YouvText.meta(context)?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.isPaid});

  final String label;
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isPaid
            ? AppColors.primary.withValues(alpha: 0.12)
            : AppColors.background,
        borderRadius: BorderRadius.circular(YouvRadii.pill),
        border: Border.all(
          color: isPaid
              ? AppColors.primary.withValues(alpha: 0.35)
              : AppColors.hairline,
        ),
      ),
      child: Text(
        label.isEmpty ? 'Unknown' : label,
        style: YouvText.meta(context)?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isPaid ? AppColors.darkRose : AppColors.subText,
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined,
                size: 56, color: AppColors.subText),
            const SizedBox(height: 12),
            Text('No orders yet', style: YouvText.subtitle(context)),
            const SizedBox(height: 8),
            Text(
              'Your purchase history will appear here after checkout.',
              textAlign: TextAlign.center,
              style: YouvText.meta(context),
            ),
            const SizedBox(height: 20),
            YouvPrimaryButton(label: 'Refresh', onTap: onRetry),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: AppColors.error),
            const SizedBox(height: 12),
            Text('Could not load orders', style: YouvText.subtitle(context)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: YouvText.meta(context),
            ),
            const SizedBox(height: 20),
            YouvPrimaryButton(label: 'Retry', onTap: onRetry),
          ],
        ),
      ),
    );
  }
}
