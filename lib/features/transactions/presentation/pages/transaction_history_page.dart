import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../data/models/order_model.dart';
import '../cubit/order_cubit.dart';
import 'order_details_page.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({
    super.key,
    this.initialTab = 0,
    this.openLatestOnLoad = false,
  });

  /// 0 = Recent, 1 = Completed
  final int initialTab;
  final bool openLatestOnLoad;

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  bool _openedLatest = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<OrderCubit>().loadOrders(reason: 'history-open');
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _retry() {
    context.read<OrderCubit>().loadOrders(reason: 'retry');
  }

  Future<void> _openDetails(OrderModel order) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailsPage(
          orderId: order.detailId,
          preview: order,
        ),
      ),
    );
  }

  List<OrderModel> _recent(List<OrderModel> all) => all;

  List<OrderModel> _completed(List<OrderModel> all) =>
      all.where((t) => t.isCompleted).toList(growable: false);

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
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order history',
                            style: YouvText.display(context)?.copyWith(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Your past purchases & receipts',
                            style: YouvText.meta(context)?.copyWith(
                              color: AppColors.subText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: YouvSurfaces.inset(radius: YouvRadii.m),
                  child: TabBar(
                    controller: _tabs,
                    indicator: BoxDecoration(
                      color: AppColors.primaryDeep,
                      borderRadius: BorderRadius.circular(YouvRadii.m),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.subText,
                    labelStyle: YouvText.meta(context)?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                    unselectedLabelStyle: YouvText.meta(context)?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    tabs: const [
                      Tab(text: 'Recent'),
                      Tab(text: 'Completed'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocConsumer<OrderCubit, OrderState>(
                  listenWhen: (prev, curr) =>
                      widget.openLatestOnLoad &&
                      !_openedLatest &&
                      !curr.loading &&
                      curr.orders.isNotEmpty,
                  listener: (context, state) {
                    _openedLatest = true;
                    _openDetails(state.orders.first);
                  },
                  builder: (context, state) {
                    if (state.loading && state.orders.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryDeep,
                        ),
                      );
                    }

                    if (state.error != null && state.orders.isEmpty) {
                      return _ErrorView(message: state.error!, onRetry: _retry);
                    }

                    if (state.orders.isEmpty) {
                      return _EmptyView(onRetry: _retry);
                    }

                    return TabBarView(
                      controller: _tabs,
                      children: [
                        _OrderList(
                          orders: _recent(state.orders),
                          emptyMessage: 'No recent orders yet.',
                          onRefresh: () => context
                              .read<OrderCubit>()
                              .loadOrders(reason: 'pull-refresh'),
                          onTap: _openDetails,
                        ),
                        _OrderList(
                          orders: _completed(state.orders),
                          emptyMessage: 'No completed orders yet.',
                          onRefresh: () => context
                              .read<OrderCubit>()
                              .loadOrders(reason: 'pull-refresh'),
                          onTap: _openDetails,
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

class _OrderList extends StatelessWidget {
  const _OrderList({
    required this.orders,
    required this.emptyMessage,
    required this.onRefresh,
    required this.onTap,
  });

  final List<OrderModel> orders;
  final String emptyMessage;
  final Future<void> Function() onRefresh;
  final ValueChanged<OrderModel> onTap;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Text(emptyMessage, style: YouvText.meta(context)),
      );
    }

    return RefreshIndicator(
      color: AppColors.primaryDeep,
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final order = orders[i];
          return _OrderCard(
            order: order,
            onTap: () => onTap(order),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = order.items.take(2).toList(growable: false);
    final count = order.itemCount > 0
        ? order.itemCount
        : order.items.fold<int>(0, (s, p) => s + p.quantity);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(YouvRadii.l),
        child: Ink(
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
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: AppColors.softPinkGradient,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_rounded,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: YouvText.subtitle(context)?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            order.formattedDate,
                            if (count > 0)
                              '$count item${count == 1 ? '' : 's'}',
                          ].join(' · '),
                          style: YouvText.meta(context)?.copyWith(
                            color: AppColors.subText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusChip(
                    label: order.statusLabel,
                    emphasize: order.isCompleted,
                  ),
                ],
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < preview.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                preview[i].productName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: YouvText.meta(context)?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '×${preview[i].quantity}',
                              style: YouvText.meta(context)?.copyWith(
                                color: AppColors.subText,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (order.items.length > preview.length) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '+${order.items.length - preview.length} more',
                            style: YouvText.meta(context)?.copyWith(
                              fontSize: 11,
                              color: AppColors.subText,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    '₹${order.total.toStringAsFixed(2)}',
                    style: YouvText.subtitle(context)?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.paymentModeLabel,
                    style: YouvText.meta(context)?.copyWith(
                      color: AppColors.subText,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDeep,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View details',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.emphasize});

  final String label;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: emphasize
            ? AppColors.success.withValues(alpha: 0.12)
            : AppColors.tint,
        borderRadius: BorderRadius.circular(YouvRadii.pill),
        border: Border.all(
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
          color: emphasize ? AppColors.success : AppColors.subText,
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
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: AppColors.softPinkGradient,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.hairline),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 40,
                color: AppColors.primaryDeep,
              ),
            ),
            const SizedBox(height: 20),
            Text('No orders yet', style: YouvText.title(context)),
            const SizedBox(height: 8),
            Text(
              'When you complete a purchase, it will show up here.',
              textAlign: TextAlign.center,
              style: YouvText.meta(context)?.copyWith(color: AppColors.subText),
            ),
            const SizedBox(height: 20),
            TextButton(onPressed: onRetry, child: const Text('Refresh')),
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
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text('Couldn’t load orders', style: YouvText.title(context)),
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
