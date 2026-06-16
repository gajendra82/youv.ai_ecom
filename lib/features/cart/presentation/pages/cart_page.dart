import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../checkout/presentation/pages/checkout_page.dart';
import '../bloc/cart_cubit.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key, this.onBrowseShop});

  final VoidCallback? onBrowseShop;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.items.isEmpty) {
          return _EmptyCart(onBrowseShop: onBrowseShop);
        }
        return _CartContent(state: state);
      },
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
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Text(
                    'Cart',
                    style: YouvText.display(context)?.copyWith(fontSize: 30),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 112,
                        height: 112,
                        decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 44,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Your ritual starts here',
                        textAlign: TextAlign.center,
                        style: YouvText.title(context),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          'Discover curated skincare tailored to your skin profile.',
                          textAlign: TextAlign.center,
                          style: YouvText.meta(context)?.copyWith(
                            color: AppColors.subText,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: const [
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
                      ),
                      const SizedBox(height: 28),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartContent extends StatelessWidget {
  const _CartContent({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your cart',
                          style: YouvText.display(context)?.copyWith(fontSize: 30),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${state.totalItems} item${state.totalItems == 1 ? '' : 's'}',
                          style: YouvText.meta(context)
                              ?.copyWith(color: AppColors.subText),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(YouvRadii.pill),
                    ),
                    child: Text(
                      '${state.totalItems}',
                      style: YouvText.meta(context)?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: state.items.length,
                separatorBuilder: (_, __) =>
                    const YouvHairline(indent: 20, endIndent: 20),
                itemBuilder: (ctx, i) => _CartItemRow(item: state.items[i]),
              ),
            ),
            Container(
              decoration: YouvSurfaces.card(
                color: AppColors.surfaceMuted,
                radius: 0,
                border: const BorderSide(color: AppColors.hairline),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Column(
                children: [
                  _SummaryRow(label: 'Subtotal', value: state.subTotal),
                  _SummaryRow(label: 'Tax (GST)', value: state.tax),
                  _SummaryRow(
                    label: 'Delivery',
                    value: state.delivery,
                    valueWidget: state.delivery == 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'FREE',
                              style: YouvText.meta(context)?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.success,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: YouvHairline(),
                  ),
                  _SummaryRow(
                    label: 'Order total',
                    value: state.orderTotal,
                    highlight: true,
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20, 10, 20, bottom > 0 ? bottom : 16),
              decoration: YouvSurfaces.card(
                radius: 0,
                border: const BorderSide(color: AppColors.hairline),
                shadows: context.youv.shadowSoft,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.totalItems} item${state.totalItems == 1 ? '' : 's'}',
                          style: YouvText.meta(context)
                              ?.copyWith(color: AppColors.subText),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '₹ ${state.orderTotal.toStringAsFixed(2)}',
                          style: YouvText.title(context)?.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(YouvRadii.m),
                        ),
                      ),
                      onPressed: () async {
                        final ok = await ensureAuthenticated(context);
                        if (!ok || !context.mounted) return;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutPage(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Checkout',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: Colors.white),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
                    ),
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

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: YouvSurfaces.inset(radius: YouvRadii.m),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(YouvRadii.m),
              child: item.product.image.isEmpty
                  ? const Center(
                      child: Icon(
                        Icons.spa_outlined,
                        color: AppColors.text,
                        size: 28,
                      ),
                    )
                  : item.product.image.startsWith('assets/')
                      ? Image.asset(item.product.image, fit: BoxFit.contain)
                      : Image.network(
                          item.product.image,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.spa_outlined, color: AppColors.text),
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
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.product.displayCategory.toUpperCase(),
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: AppColors.subText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹ ${item.product.price.toStringAsFixed(0)}',
                  style: YouvText.subtitle(context)?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(10),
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
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '${item.quantity}',
                    style: YouvText.body(context)?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StepBtn(
                  icon: Icons.add_rounded,
                  onTap: () =>
                      context.read<CartCubit>().addProduct(item.product),
                ),
              ],
            ),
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
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 17, color: AppColors.text),
        ),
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
  });

  final String label;
  final double value;
  final bool highlight;
  final Widget? valueWidget;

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
              fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
              fontSize: highlight ? 14 : 13,
            ),
          ),
          const Spacer(),
          valueWidget ??
              Text(
                value == 0 && !highlight
                    ? '₹ 0.00'
                    : '₹ ${value.toStringAsFixed(2)}',
                style: YouvText.meta(context)?.copyWith(
                  color: highlight ? AppColors.text : AppColors.text,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                  fontSize: highlight ? 15 : 13,
                ),
              ),
        ],
      ),
    );
  }
}
