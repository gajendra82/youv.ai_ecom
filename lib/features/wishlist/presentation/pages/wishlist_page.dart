import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../../core/utils/network_image_url.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../shop/data/models/product_model.dart';
import '../../../shop/presentation/pages/product_details_page.dart';
import '../cubit/wishlist_cubit.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        foregroundColor: AppColors.text,
        title: Text(
          'Wishlist',
          style: YouvText.subtitle(context)?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: BlocBuilder<WishlistCubit, WishlistState>(
        builder: (context, state) {
          if (state.loading && state.items.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryDeep),
            );
          }

          if (state.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
                      child: const Icon(
                        Icons.favorite_border_rounded,
                        size: 40,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('Your wishlist is empty', style: YouvText.title(context)),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the heart on a product to save it here.',
                      textAlign: TextAlign.center,
                      style: YouvText.meta(context)?.copyWith(
                        color: AppColors.subText,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.of(context).padding.bottom + 24,
            ),
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) => _WishlistCard(product: state.items[i]),
          );
        },
      ),
    );
  }
}

class _WishlistCard extends StatelessWidget {
  const _WishlistCard({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final imageUrl = normalizeNetworkImageUrl(product.image);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailsPage(product: product),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.hairline),
            boxShadow: context.youv.shadowSoft,
          ),
          child: Row(
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageUrl.isEmpty
                    ? const Icon(Icons.spa_outlined, color: AppColors.primaryDeep)
                    : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.spa_outlined,
                          color: AppColors.primaryDeep,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: YouvText.meta(context)?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (product.displayCategory.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        product.displayCategory,
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 11,
                          color: AppColors.subText,
                        ),
                      ),
                    ],
                    if (product.showPrice) ...[
                      const SizedBox(height: 8),
                      Text(
                        '₹ ${product.price.toStringAsFixed(0)}',
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDeep,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    onPressed: () =>
                        context.read<WishlistCubit>().remove(product.id),
                    icon: const Icon(
                      Icons.favorite_rounded,
                      color: AppColors.danger,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      context.read<CartCubit>().addProduct(product);
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('${product.shortTitle} added to cart'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                    },
                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.primaryDeep,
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
