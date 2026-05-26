import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/auth_gate.dart';
import '../../../checkout/presentation/pages/checkout_page.dart';
import '../bloc/cart_cubit.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.items.isEmpty) {
          return _EmptyCart();
        }
        return _CartContent(state: state);
      },
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 44,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Your cart is empty',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.darkMaroon,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add products to see them here.',
            style: GoogleFonts.poppins(fontSize: 14, color: AppColors.subText),
          ),
        ],
      ),
    );
  }
}

// ─── Cart Content ─────────────────────────────────────────────────────────────

class _CartContent extends StatelessWidget {
  const _CartContent({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── Header ──
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              bottom: BorderSide(color: AppColors.border, width: 0.8),
            ),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Cart',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkMaroon,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    '${state.totalItems} item${state.totalItems == 1 ? '' : 's'}',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.subText,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${state.totalItems}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Items list ──
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            itemCount: state.items.length,
            separatorBuilder: (_, i) =>
                const Divider(height: 1, indent: 20, endIndent: 20),
            itemBuilder: (context, index) {
              final item = state.items[index];
              return _CartItemRow(item: item);
            },
          ),
        ),

        // ── Order summary ──
        Container(
          decoration: BoxDecoration(
            color: AppColors.mauveLight.withValues(alpha: 0.5),
            border: const Border(
              top: BorderSide(color: AppColors.border, width: 0.8),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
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
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'FREE',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2E7D32),
                          ),
                        ),
                      )
                    : null,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
              _SummaryRow(
                label: 'Order Total',
                value: state.orderTotal,
                highlight: true,
              ),
            ],
          ),
        ),

        // ── Checkout bar ──
        Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(
              top: BorderSide(color: AppColors.border, width: 0.8),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.totalItems} item${state.totalItems == 1 ? '' : 's'} in cart',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.subText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '₹ ${state.orderTotal.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepBrick,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepBrick.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(160, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  onPressed: () async {
                    final loggedIn = await ensureAuthenticated(context);
                    if (!loggedIn || !context.mounted) return;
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
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Cart Item Row ────────────────────────────────────────────────────────────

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
          // Product image
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.mauveLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: item.product.image.isEmpty
                  ? const Center(
                      child: Icon(
                        Icons.spa_outlined,
                        color: AppColors.mediumRose,
                        size: 28,
                      ),
                    )
                  : item.product.image.startsWith('assets/')
                  ? Image.asset(item.product.image, fit: BoxFit.contain)
                  : Image.network(
                      item.product.image,
                      fit: BoxFit.contain,
                      errorBuilder: (_, err, stack) => const Center(
                        child: Icon(
                          Icons.spa_outlined,
                          color: AppColors.mediumRose,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.product.displayCategory.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.subText,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹ ${item.product.price.toStringAsFixed(0)}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.deepBrick,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Qty stepper
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.mauveLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.deepBrick.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StepperBtn(
                  icon: item.quantity == 1
                      ? Icons.delete_outline_rounded
                      : Icons.remove_rounded,
                  onTap: () => context
                      .read<CartCubit>()
                      .updateQuantity(item.product.id, item.quantity - 1),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    '${item.quantity}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepBrick,
                    ),
                  ),
                ),
                _StepperBtn(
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

class _StepperBtn extends StatelessWidget {
  const _StepperBtn({required this.icon, required this.onTap});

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
          width: 36,
          height: 36,
          child: Icon(icon, size: 18, color: AppColors.deepBrick),
        ),
      ),
    );
  }
}

// ─── Summary Row ──────────────────────────────────────────────────────────────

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
            style: GoogleFonts.poppins(
              color: highlight ? AppColors.darkMaroon : AppColors.subText,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
              fontSize: highlight ? 15 : 13,
            ),
          ),
          const Spacer(),
          valueWidget ??
              Text(
                value == 0 && !highlight
                    ? '₹ 0.00'
                    : '₹ ${value.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  color: highlight ? AppColors.deepBrick : AppColors.text,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                  fontSize: highlight ? 16 : 13,
                ),
              ),
        ],
      ),
    );
  }
}

