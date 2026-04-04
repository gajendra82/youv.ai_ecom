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
          return const Center(
            child: Text(
              'Your cart is empty',
              style: TextStyle(fontSize: 16, color: AppColors.subText),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
              child: Row(
                children: [
                  Text(
                    'Your Cart',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.roseSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${state.totalItems} item',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.maroon,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                itemCount: state.items.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = state.items[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 10, 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: item.product.image.isEmpty
                                ? Container(
                                    color: AppColors.roseSoft,
                                    alignment: Alignment.center,
                                    child: const Icon(
                                      Icons.shopping_bag_outlined,
                                      color: AppColors.maroon,
                                    ),
                                  )
                                : item.product.image.startsWith('assets/')
                                ? Image.asset(
                                    item.product.image,
                                    fit: BoxFit.contain,
                                  )
                                : Image.network(
                                    item.product.image,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) => Container(
                                      color: AppColors.roseSoft,
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.shopping_bag_outlined,
                                        color: AppColors.maroon,
                                      ),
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
                                item.product.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.product.displayCategory.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.subText,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '₹ ${item.product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: AppColors.pink,
                                  fontSize: 24,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.roseSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.maroon.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _StepperButton(
                                icon: item.quantity == 1
                                    ? Icons.delete_outline_rounded
                                    : Icons.remove_rounded,
                                onTap: () => context
                                    .read<CartCubit>()
                                    .updateQuantity(
                                      item.product.id,
                                      item.quantity - 1,
                                    ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  '${item.quantity}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.maroon,
                                  ),
                                ),
                              ),
                              _StepperButton(
                                icon: Icons.add_rounded,
                                onTap: () => context
                                    .read<CartCubit>()
                                    .addProduct(item.product),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.roseSoft.withValues(alpha: 0.6),
                border: const Border(
                  top: BorderSide(color: AppColors.border, width: 0.8),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                children: [
                  _TotalRow(label: 'Sub Total', value: state.subTotal),
                  _TotalRow(label: 'Tax', value: state.tax),
                  _TotalRow(label: 'Delivery Charges', value: state.delivery),
                  _TotalRow(
                    label: 'Order Total',
                    value: state.orderTotal,
                    highlight: true,
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.totalItems} item in cart',
                          style: const TextStyle(color: AppColors.subText),
                        ),
                        Text(
                          '₹ ${state.orderTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 32,
                            color: AppColors.pink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 180,
                    child: FilledButton(
                      onPressed: () async {
                        final loggedIn = await ensureAuthenticated(context);
                        if (!loggedIn || !context.mounted) return;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CheckoutPage(),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.pink,
                      ),
                      child: const Text('Secure Checkout'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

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
          child: Icon(icon, size: 18, color: AppColors.maroon),
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final double value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      color: highlight ? AppColors.maroon : AppColors.text,
      fontWeight: highlight ? FontWeight.w700 : FontWeight.w400,
      fontSize: highlight ? 16 : 14,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(label, style: textStyle),
          const Spacer(),
          Text('₹ ${value.toStringAsFixed(2)}', style: textStyle),
        ],
      ),
    );
  }
}
