import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/auth_gate.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../data/models/product_model.dart';
import '../bloc/product_bloc.dart';
import 'product_details_page.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state.status == ProductStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        // If products haven't been loaded yet, prompt the user to sign in
        if (state.status == ProductStatus.initial) {
          return BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              if (authState.isLoggedIn) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  context.read<ProductBloc>().add(const ProductsRequested());
                });
                return const Center(child: CircularProgressIndicator());
              }
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 48,
                        color: AppColors.subText,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Sign in to browse products',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.subText,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.pink,
                        ),
                        onPressed: () => ensureAuthenticated(context),
                        child: const Text('Sign In'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }

        if (state.status == ProductStatus.failure) {
          return _ErrorView(
            message: state.errorMessage ?? 'Something went wrong',
          );
        }

        return RefreshIndicator(
          color: AppColors.maroon,
          onRefresh: () async =>
              context.read<ProductBloc>().add(const ProductsRequested()),
          child: CustomScrollView(
            slivers: [
              // ── Top padding + Title ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Text(
                    'Shop',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                ),
              ),

              // ── Category chips ──
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 52,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = state.categories[index];
                      final selected = category == state.selectedCategory;

                      return FilterChip(
                        selected: selected,
                        label: Text(category),
                        labelStyle: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: selected ? Colors.white : AppColors.text,
                        ),
                        backgroundColor: AppColors.surface,
                        selectedColor: AppColors.maroon,
                        checkmarkColor: Colors.white,
                        side: BorderSide(
                          color: selected ? AppColors.maroon : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        onSelected: (_) {
                          context.read<ProductBloc>().add(
                            ProductCategoryChanged(category),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),

              // ── Product count ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: Text(
                    '${state.visibleProducts.length} products',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.subText,
                    ),
                  ),
                ),
              ),

              // ── Product grid ──
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.54,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: state.visibleProducts.length,
                  itemBuilder: (context, index) {
                    final product = state.visibleProducts[index];
                    return _ProductCard(product: product);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailsPage(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: AppColors.maroon.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5F1EF),
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      child: Image.network(
                        product.image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 40,
                            color: AppColors.border,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Discount badge
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.maroon,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${product.discountPercent}% OFF',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Details ──
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.shortTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.text,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '₹ ${product.price.toStringAsFixed(0)}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Add-to-cart / Qty stepper
                  BlocBuilder<CartCubit, CartState>(
                    builder: (context, cartState) {
                      final cartItem = cartState.items.where(
                        (item) => item.product.id == product.id,
                      );
                      final qty = cartItem.isNotEmpty
                          ? cartItem.first.quantity
                          : 0;

                      if (qty == 0) {
                        return SizedBox(
                          width: double.infinity,
                          height: 34,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.maroon,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              textStyle: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: () {
                              context.read<CartCubit>().addProduct(product);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.shortTitle} added',
                                    ),
                                    duration: const Duration(seconds: 1),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                            },
                            icon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 16,
                            ),
                            label: const Text('Add'),
                          ),
                        );
                      }

                      // ── Qty stepper ──
                      return Container(
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.roseSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.maroon.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            _StepperButton(
                              icon: qty == 1
                                  ? Icons.delete_outline_rounded
                                  : Icons.remove_rounded,
                              onTap: () {
                                context.read<CartCubit>().updateQuantity(
                                  product.id,
                                  qty - 1,
                                );
                              },
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  '$qty',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.maroon,
                                  ),
                                ),
                              ),
                            ),
                            _StepperButton(
                              icon: Icons.add_rounded,
                              onTap: () {
                                context.read<CartCubit>().addProduct(product);
                              },
                            ),
                          ],
                        ),
                      );
                    },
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
          height: 34,
          child: Icon(icon, size: 18, color: AppColors.maroon),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 42,
              color: AppColors.subText,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () =>
                  context.read<ProductBloc>().add(const ProductsRequested()),
              style: FilledButton.styleFrom(backgroundColor: AppColors.pink),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
