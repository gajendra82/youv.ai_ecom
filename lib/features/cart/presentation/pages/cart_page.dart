import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../checkout/presentation/pages/checkout_page.dart';
import '../../data/models/cart_offer_model.dart';
import '../bloc/cart_cubit.dart';

class CartPage extends StatefulWidget {
  const CartPage({
    super.key,
    this.onBrowseShop,
    this.isActive = true,
  });

  final VoidCallback? onBrowseShop;

  /// True when this tab is the visible child of [IndexedStack].
  final bool isActive;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchCart());
    }
  }

  @override
  void didUpdateWidget(covariant CartPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _fetchCart();
    }
  }

  void _fetchCart() {
    if (!mounted || !widget.isActive) return;
    context.read<CartCubit>().fetchCart();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.loading && state.items.isEmpty) {
          return const _CartLoading();
        }

        if (state.error != null && state.items.isEmpty) {
          return _CartError(
            message: state.error!,
            onRetry: _fetchCart,
            onBrowseShop: widget.onBrowseShop,
          );
        }

        if (state.items.isEmpty) {
          return _EmptyCart(onBrowseShop: widget.onBrowseShop);
        }

        return _CartContent(
          state: state,
          onRefresh: () => context.read<CartCubit>().fetchCart(),
        );
      },
    );
  }
}

class _CartLoading extends StatelessWidget {
  const _CartLoading();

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
        child: const SafeArea(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primaryDeep),
          ),
        ),
      ),
    );
  }
}

class _CartError extends StatelessWidget {
  const _CartError({
    required this.message,
    required this.onRetry,
    this.onBrowseShop,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onBrowseShop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Couldn’t load cart',
                style: YouvText.title(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: YouvText.meta(context)?.copyWith(color: AppColors.subText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryDeep,
                ),
                child: const Text('Retry'),
              ),
              if (onBrowseShop != null) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: onBrowseShop,
                  child: const Text('Browse shop'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCart extends StatefulWidget {
  const _EmptyCart({this.onBrowseShop});

  final VoidCallback? onBrowseShop;

  @override
  State<_EmptyCart> createState() => _EmptyCartState();
}

class _EmptyCartState extends State<_EmptyCart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Animation<double> _fade(double begin, double end) => CurvedAnimation(
        parent: _enter,
        curve: Interval(begin, end, curve: YouvMotion.curve),
      );

  Animation<Offset> _slide(double begin, double end) => Tween<Offset>(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _enter,
          curve: Interval(begin, end, curve: YouvMotion.curve),
        ),
      );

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
              FadeTransition(
                opacity: _fade(0.0, 0.35),
                child: SlideTransition(
                  position: _slide(0.0, 0.35),
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: _CartHeader(itemCount: 0, showClear: false),
                  ),
                ),
              ),
              Expanded(
                child: FadeTransition(
                  opacity: _fade(0.15, 0.7),
                  child: SlideTransition(
                    position: _slide(0.15, 0.7),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            gradient: AppColors.softPinkGradient,
                            borderRadius: BorderRadius.circular(36),
                            border: Border.all(color: AppColors.hairline),
                            boxShadow: context.youv.shadowSoft,
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            size: 48,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Your bag is empty',
                          textAlign: TextAlign.center,
                          style: YouvText.title(context)?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            'Discover curated skincare and clinic essentials tailored for your glow ritual.',
                            textAlign: TextAlign.center,
                            style: YouvText.meta(context)?.copyWith(
                              color: AppColors.subText,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            YouvPill(
                              label: 'Hydration',
                              leading: Icon(Icons.water_drop_outlined,
                                  size: 14, color: AppColors.subText),
                            ),
                            YouvPill(
                              label: 'Glow',
                              leading: Icon(Icons.auto_awesome,
                                  size: 14, color: AppColors.subText),
                            ),
                            YouvPill(
                              label: 'Barrier',
                              leading: Icon(Icons.shield_outlined,
                                  size: 14, color: AppColors.subText),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: YouvPrimaryButton(
                            label: 'Discover products',
                            onTap: widget.onBrowseShop,
                            trailing: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartContent extends StatefulWidget {
  const _CartContent({
    required this.state,
    required this.onRefresh,
  });

  final CartState state;
  final Future<void> Function() onRefresh;

  @override
  State<_CartContent> createState() => _CartContentState();
}

class _CartContentState extends State<_CartContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Animation<double> _fade(double begin, double end) => CurvedAnimation(
        parent: _enter,
        curve: Interval(begin, end, curve: YouvMotion.curve),
      );

  Animation<Offset> _slide(double begin, double end) => Tween<Offset>(
        begin: const Offset(0, 0.07),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(
          parent: _enter,
          curve: Interval(begin, end, curve: YouvMotion.curve),
        ),
      );

  Future<void> _checkout() async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CheckoutPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final media = MediaQuery.of(context);
    // Floating bottom nav (~68) + outer padding (~8–12) + system inset.
    final navClearance = media.padding.bottom + 88;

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
          bottom: false,
          child: Column(
            children: [
              FadeTransition(
                opacity: _fade(0.0, 0.3),
                child: SlideTransition(
                  position: _slide(0.0, 0.3),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: _CartHeader(
                      itemCount: state.totalItems,
                      showClear: true,
                      onClear: () => context.read<CartCubit>().clear(),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FadeTransition(
                  opacity: _fade(0.12, 0.55),
                  child: RefreshIndicator(
                    color: AppColors.primaryDeep,
                    onRefresh: widget.onRefresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      children: [
                        for (var i = 0; i < state.items.length; i++) ...[
                          if (i > 0) const SizedBox(height: 12),
                          FadeTransition(
                            opacity: _fade(
                              (0.18 + (i * 0.06)).clamp(0.0, 0.75),
                              (0.43 + (i * 0.06)).clamp(0.0, 1.0),
                            ),
                            child: SlideTransition(
                              position: _slide(
                                (0.18 + (i * 0.06)).clamp(0.0, 0.75),
                                (0.43 + (i * 0.06)).clamp(0.0, 1.0),
                              ),
                              child: _CartItemCard(item: state.items[i]),
                            ),
                          ),
                        ],
                        if (state.hasOffers) ...[
                          const SizedBox(height: 16),
                          _CartOffersSection(state: state),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              FadeTransition(
                opacity: _fade(0.45, 0.9),
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.12),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: _enter,
                      curve: const Interval(0.45, 0.9, curve: YouvMotion.curve),
                    ),
                  ),
                  child: _CheckoutPanel(
                    state: state,
                    bottomInset: navClearance,
                    onCheckout: _checkout,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({
    required this.itemCount,
    required this.showClear,
    this.onClear,
  });

  final int itemCount;
  final bool showClear;
  final VoidCallback? onClear;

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
                'YouV.AI',
                style: YouvText.meta(context)?.copyWith(
                  fontSize: 12,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your cart',
                style: YouvText.display(context)?.copyWith(
                  fontSize: 30,
                  height: 1.05,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                itemCount == 0
                    ? 'Ready when you are'
                    : '$itemCount item${itemCount == 1 ? '' : 's'} selected',
                style: YouvText.meta(context)?.copyWith(
                  color: AppColors.subText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (itemCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(YouvRadii.pill),
              boxShadow: context.youv.shadowSoft,
            ),
            child: Text(
              '$itemCount',
              style: YouvText.meta(context)?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (showClear && itemCount > 0) ...[
          const SizedBox(width: 8),
          YouvIconButton(
            icon: Icons.delete_outline_rounded,
            semanticLabel: 'Clear cart',
            onTap: onClear,
          ),
        ],
      ],
    );
  }
}

class _CartItemCard extends StatefulWidget {
  const _CartItemCard({required this.item});

  final CartItem item;

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: YouvMotion.fast,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(YouvRadii.l),
          border: Border.all(color: AppColors.hairline),
          boxShadow: context.youv.shadowSoft,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                gradient: AppColors.softPinkGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: item.product.image.isEmpty
                    ? const Center(
                        child: Icon(
                          Icons.spa_outlined,
                          color: AppColors.primaryDeep,
                          size: 30,
                        ),
                      )
                    : item.product.image.startsWith('assets/')
                        ? Image.asset(item.product.image, fit: BoxFit.contain)
                        : Image.network(
                            item.product.image,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(
                                Icons.spa_outlined,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: YouvText.body(context)?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.product.displayCategory.toUpperCase(),
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.6,
                      color: AppColors.subText,
                    ),
                  ),
                  if (item.appliedOffer != null) ...[
                    const SizedBox(height: 8),
                    _OfferPill(
                      title: item.appliedOffer!.title,
                      subtitle: item.appliedOffer!.discountLabel,
                      applied: true,
                    ),
                  ] else if (item.applicableOffers.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _OfferPill(
                      title: item.applicableOffers.first.title,
                      subtitle: item.applicableOffers.first.discountLabel.isEmpty
                          ? 'Offer available'
                          : item.applicableOffers.first.discountLabel,
                      applied: false,
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        '₹ ${item.displayUnitPrice.toStringAsFixed(0)}',
                        style: YouvText.subtitle(context)?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                      if (item.quantity > 1) ...[
                        const SizedBox(width: 8),
                        Text(
                          '· ₹ ${item.displayLineTotal.toStringAsFixed(0)}',
                          style: YouvText.meta(context)?.copyWith(
                            color: AppColors.subText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _QtyControl(item: item),
                      const Spacer(),
                      GestureDetector(
                        onTapDown: (_) => setState(() => _pressed = true),
                        onTapCancel: () => setState(() => _pressed = false),
                        onTapUp: (_) => setState(() => _pressed = false),
                        onTap: () => context
                            .read<CartCubit>()
                            .removeCartItem(item),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.hairline),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.subText,
                          ),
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
  }
}

class _QtyControl extends StatelessWidget {
  const _QtyControl({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: item.quantity == 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onTap: () => context.read<CartCubit>().updateQuantity(
                  item.product.id,
                  item.quantity - 1,
                ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '${item.quantity}',
              style: YouvText.body(context)?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _StepBtn(
            icon: Icons.add_rounded,
            onTap: () => context.read<CartCubit>().addProduct(item.product),
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 38,
          child: Icon(icon, size: 18, color: AppColors.text),
        ),
      ),
    );
  }
}

class _CheckoutPanel extends StatelessWidget {
  const _CheckoutPanel({
    required this.state,
    required this.bottomInset,
    required this.onCheckout,
  });

  final CartState state;
  final double bottomInset;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottomInset),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.hairline),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkRose.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SummaryRow(label: 'Subtotal', value: state.subTotal),
          if (state.discountTotal > 0)
            _SummaryRow(
              label: 'Offer discount',
              value: state.discountTotal,
              valueColor: AppColors.success,
              isDiscount: true,
            ),
          if (state.tax > 0) _SummaryRow(label: 'Tax (GST)', value: state.tax),
          _SummaryRow(
            label: 'Delivery',
            value: state.delivery,
            valueWidget: state.delivery == 0
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'FREE',
                      style: YouvText.meta(context)?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  )
                : null,
          ),
          if (state.appliedOffers.isNotEmpty) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: state.appliedOffers
                    .map(
                      (o) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          o.title,
                          style: YouvText.meta(context)?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: YouvHairline(),
          ),
          _SummaryRow(
            label: 'Payable total',
            value: state.orderTotal,
            highlight: true,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryDeep,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: onCheckout,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Checkout · ₹ ${state.orderTotal.toStringAsFixed(0)}',
                    style: YouvText.body(context)?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartOffersSection extends StatelessWidget {
  const _CartOffersSection({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final offers = state.availableOffers.isNotEmpty
        ? state.availableOffers
        : state.appliedOffers;

    if (offers.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairline),
        boxShadow: context.youv.shadowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.local_offer_outlined,
                  size: 18,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offers on your cart',
                      style: YouvText.subtitle(context)?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (state.discountTotal > 0)
                      Text(
                        'You’re saving ₹ ${state.discountTotal.toStringAsFixed(0)}',
                        style: YouvText.meta(context)?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...offers.map(
            (offer) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OfferInfoTile(offer: offer),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferInfoTile extends StatelessWidget {
  const _OfferInfoTile({required this.offer});

  final CartOfferModel offer;

  @override
  Widget build(BuildContext context) {
    final applied = offer.isApplied;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: applied
            ? AppColors.success.withValues(alpha: 0.08)
            : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: applied
              ? AppColors.success.withValues(alpha: 0.28)
              : AppColors.hairline,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            applied ? Icons.check_circle_rounded : Icons.sell_outlined,
            size: 18,
            color: applied ? AppColors.success : AppColors.primaryDeep,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.title,
                  style: YouvText.meta(context)?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                if (offer.discountLabel.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    offer.discountLabel,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 12,
                      color: AppColors.subText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                if (offer.estimatedDiscount > 0 &&
                    !offer.discountLabel.contains('Save')) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Est. save ₹ ${offer.estimatedDiscount.toStringAsFixed(0)}',
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 12,
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: applied
                  ? AppColors.success.withValues(alpha: 0.14)
                  : AppColors.tint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              applied ? 'Applied' : 'Available',
              style: YouvText.meta(context)?.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: applied ? AppColors.success : AppColors.primaryDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferPill extends StatelessWidget {
  const _OfferPill({
    required this.title,
    required this.subtitle,
    required this.applied,
  });

  final String title;
  final String subtitle;
  final bool applied;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: applied
            ? AppColors.success.withValues(alpha: 0.10)
            : AppColors.tint,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: applied
              ? AppColors.success.withValues(alpha: 0.25)
              : AppColors.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_offer_rounded,
            size: 13,
            color: applied ? AppColors.success : AppColors.primaryDeep,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              subtitle.isEmpty ? title : '$title · $subtitle',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: YouvText.meta(context)?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: applied ? AppColors.success : AppColors.primaryDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
    this.valueWidget,
    this.valueColor,
    this.isDiscount = false,
  });

  final String label;
  final double value;
  final bool highlight;
  final Widget? valueWidget;
  final Color? valueColor;
  final bool isDiscount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            label,
            style: YouvText.meta(context)?.copyWith(
              color: highlight ? AppColors.text : AppColors.subText,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              fontSize: highlight ? 15 : 13,
            ),
          ),
          const Spacer(),
          valueWidget ??
              Text(
                '${isDiscount ? '− ' : ''}₹ ${value.toStringAsFixed(2)}',
                style: YouvText.meta(context)?.copyWith(
                  color: valueColor ?? AppColors.text,
                  fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
                  fontSize: highlight ? 16 : 13,
                ),
              ),
        ],
      ),
    );
  }
}
