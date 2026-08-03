import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../data/models/order_model.dart';
import '../cubit/order_cubit.dart';

/// Fetches and shows full order info from GET /api/app/orders/{id}.
class OrderDetailsPage extends StatefulWidget {
  const OrderDetailsPage({
    super.key,
    required this.orderId,
    this.preview,
  });

  final int orderId;
  final OrderModel? preview;

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrderCubit>().loadOrderDetail(
            widget.orderId,
            reason: 'details-open',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFF7F7),
              AppColors.lightPink,
              Color(0xFFF8E8EA),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: AppColors.text,
                    ),
                    Expanded(
                      child: Text(
                        'Order details',
                        style: YouvText.display(context)?.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<OrderCubit, OrderState>(
                  builder: (context, state) {
                    final order = state.selectedOrder ?? widget.preview;

                    if (state.detailLoading && order == null) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryDeep,
                        ),
                      );
                    }

                    if (order == null) {
                      return _ErrorBody(
                        message: state.detailError ?? 'Order not found',
                        onRetry: () => context.read<OrderCubit>().loadOrderDetail(
                              widget.orderId,
                              reason: 'retry',
                            ),
                      );
                    }

                    return Stack(
                      children: [
                        _OrderDetailsBody(order: order),
                        if (state.detailLoading)
                          const Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderDetailsBody extends StatelessWidget {
  const _OrderDetailsBody({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final tx = order;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.darkBgStart,
                AppColors.darkBgEnd,
                AppColors.darkRose,
              ],
            ),
            borderRadius: BorderRadius.circular(YouvRadii.xl),
            boxShadow: context.youv.shadowSoft,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tx.displayTitle,
                      style: YouvText.subtitle(context)?.copyWith(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _Chip(
                    label: tx.statusLabel,
                    emphasize: tx.isCompleted,
                    onDark: true,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                tx.formattedDate,
                style: YouvText.meta(context)?.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
              if (tx.paymentStatus.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Payment: ${tx.paymentStatus}',
                  style: YouvText.meta(context)?.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                'Order total',
                style: YouvText.meta(context)?.copyWith(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '₹${tx.total.toStringAsFixed(2)}',
                style: YouvText.display(context)?.copyWith(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Paid via ${tx.paymentModeLabel}',
                style: YouvText.meta(context)?.copyWith(
                  color: AppColors.gold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        const _SectionTitle(title: 'Order status'),
        const SizedBox(height: 10),
        _StatusTimeline(order: tx),

        const SizedBox(height: 22),
        _SectionTitle(
          title: tx.items.isEmpty
              ? 'Cart items'
              : 'Cart items (${tx.items.length})',
        ),
        const SizedBox(height: 10),
        if (tx.items.isEmpty)
          const _EmptyCard(
            message: 'No product details available for this order.',
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(YouvRadii.l),
              border: Border.all(color: AppColors.hairline),
              boxShadow: context.youv.shadowSoft,
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                for (var i = 0; i < tx.items.length; i++) ...[
                  if (i > 0) ...[
                    const SizedBox(height: 10),
                    const YouvHairline(),
                    const SizedBox(height: 10),
                  ],
                  _ItemRow(item: tx.items[i]),
                ],
              ],
            ),
          ),

        if (tx.hasShippingInfo) ...[
          const SizedBox(height: 22),
          const _SectionTitle(title: 'Shipping'),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(YouvRadii.l),
              border: Border.all(color: AppColors.hairline),
              boxShadow: context.youv.shadowSoft,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_shipping_outlined,
                        color: AppColors.primaryDeep,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Shipping status',
                            style: YouvText.meta(context)?.copyWith(
                              color: AppColors.subText,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tx.shippingStatusLabel,
                            style: YouvText.meta(context)?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _Chip(
                      label: tx.shippingStatusLabel,
                      emphasize: tx.shippingStatus
                              .toLowerCase()
                              .contains('deliver'),
                    ),
                  ],
                ),
                if (tx.shippingDetails.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: YouvHairline(),
                  ),
                  _InfoRow(
                    icon: Icons.info_outline_rounded,
                    label: 'Shipping details',
                    value: tx.shippingDetails,
                  ),
                ],
                _InfoRow(
                  icon: Icons.payments_outlined,
                  label: 'Shipping charges',
                  value: tx.shippingCharges <= 0
                      ? 'FREE'
                      : '₹${tx.shippingCharges.toStringAsFixed(2)}',
                ),
                if (tx.shippingAddressDisplay.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: YouvHairline(),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.primaryDeep,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tx.shippingAddress?.labelDisplay ?? 'Delivery address',
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (tx.shippingAddress != null &&
                      tx.shippingAddress!.name.isNotEmpty) ...[
                    Text(
                      tx.shippingAddress!.name,
                      style: YouvText.meta(context)?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (tx.shippingAddress!.mobile.isNotEmpty)
                      Text(
                        tx.shippingAddress!.mobile,
                        style: YouvText.meta(context)?.copyWith(
                          color: AppColors.subText,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    tx.shippingAddressDisplay,
                    style: YouvText.meta(context)?.copyWith(height: 1.45),
                  ),
                ],
              ],
            ),
          ),
        ],

        const SizedBox(height: 22),
        const _SectionTitle(title: 'Payment'),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(YouvRadii.l),
            border: Border.all(color: AppColors.hairline),
            boxShadow: context.youv.shadowSoft,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _InfoRow(
                icon: Icons.payments_outlined,
                label: 'Payment mode',
                value: tx.paymentModeLabel,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.verified_outlined,
                label: 'Payment status',
                value: (tx.payment?.status.isNotEmpty == true
                        ? tx.payment!.status
                        : tx.paymentStatus)
                    .ifEmpty('Unknown'),
              ),
              if (tx.payment != null) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: YouvHairline(),
                ),
                _InfoRow(
                  icon: Icons.currency_rupee_rounded,
                  label: 'Amount',
                  value: '₹${tx.payment!.amount.toStringAsFixed(2)}',
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 22),
        const _SectionTitle(title: 'Bill summary'),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(YouvRadii.l),
            border: Border.all(color: AppColors.hairline),
            boxShadow: context.youv.shadowSoft,
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _AmountRow(
                label: 'Items',
                value: tx.items.fold<double>(0, (s, i) => s + i.lineTotal),
              ),
              _AmountRow(
                label: 'Shipping',
                value: tx.shippingCharges,
                freeLabel: tx.shippingCharges <= 0,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: YouvHairline(),
              ),
              _AmountRow(
                label: 'Total paid',
                value: tx.total,
                bold: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text('Couldn’t load order', style: YouvText.title(context)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: YouvText.meta(context)?.copyWith(color: AppColors.subText),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryDeep,
              ),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: YouvText.subtitle(context)?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(YouvRadii.l),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Text(
        message,
        style: YouvText.meta(context)?.copyWith(color: AppColors.subText),
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final steps = order.statusSteps;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(YouvRadii.l),
        border: Border.all(color: AppColors.hairline),
        boxShadow: context.youv.shadowSoft,
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            _TimelineStep(
              label: steps[i].label,
              subtitle: steps[i].subtitle,
              done: steps[i].done,
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.subtitle,
    required this.done,
    required this.isLast,
  });

  final String label;
  final String subtitle;
  final bool done;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: done ? AppColors.primaryDeep : AppColors.surfaceMuted,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? AppColors.primaryDeep : AppColors.hairline,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: done
                    ? AppColors.primaryDeep.withValues(alpha: 0.35)
                    : AppColors.hairline,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 8 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: YouvText.meta(context)?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.text : AppColors.subText,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 12,
                      color: AppColors.subText,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryDeep),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: YouvText.meta(context))),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: YouvText.meta(context)?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final OrderItemModel item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: AppColors.softPinkGradient,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.hairline),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: item.imageUrl.isEmpty
                ? const Icon(
                    Icons.spa_outlined,
                    size: 22,
                    color: AppColors.primaryDeep,
                  )
                : Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.spa_outlined,
                      size: 22,
                      color: AppColors.primaryDeep,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                style: YouvText.meta(context)?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (item.category.isNotEmpty)
                Text(
                  item.category,
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                'Qty ${item.quantity} · ₹${item.unitPriceIncTax.toStringAsFixed(0)} each',
                style: YouvText.meta(context)?.copyWith(
                  fontSize: 12,
                  color: AppColors.subText,
                ),
              ),
            ],
          ),
        ),
        Text(
          '₹${item.lineTotal.toStringAsFixed(2)}',
          style: YouvText.meta(context)?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.freeLabel = false,
  });

  final String label;
  final double value;
  final bool bold;
  final bool freeLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            label,
            style: YouvText.meta(context)?.copyWith(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: bold ? AppColors.text : AppColors.subText,
              fontSize: bold ? 15 : 13,
            ),
          ),
          const Spacer(),
          Text(
            freeLabel ? 'FREE' : '₹${value.toStringAsFixed(2)}',
            style: YouvText.meta(context)?.copyWith(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              fontSize: bold ? 16 : 13,
              color: freeLabel
                  ? AppColors.success
                  : (bold ? AppColors.primaryDeep : AppColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.emphasize,
    this.onDark = false,
  });

  final String label;
  final bool emphasize;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final bg = onDark
        ? Colors.white.withValues(alpha: 0.14)
        : (emphasize
            ? AppColors.success.withValues(alpha: 0.12)
            : AppColors.tint);
    final fg = onDark
        ? Colors.white
        : (emphasize ? AppColors.success : AppColors.subText);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(YouvRadii.pill),
        border: onDark
            ? Border.all(color: Colors.white.withValues(alpha: 0.18))
            : Border.all(
                color: emphasize
                    ? AppColors.success.withValues(alpha: 0.35)
                    : AppColors.hairline,
              ),
      ),
      child: Text(
        label.isEmpty ? 'Placed' : label,
        style: YouvText.meta(context)?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
