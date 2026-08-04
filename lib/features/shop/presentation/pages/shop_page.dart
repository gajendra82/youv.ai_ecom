import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/cart_icon_button.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../data/models/product_model.dart';
import '../bloc/product_bloc.dart';
import 'product_details_page.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      context.read<ProductBloc>().add(const ProductLoadMore());
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      context.read<ProductBloc>().add(ProductSearchChanged(value));
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state.status == ProductStatus.loading ||
            state.status == ProductStatus.initial) {
          if (state.status == ProductStatus.initial) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<ProductBloc>().add(const ProductsRequested());
            });
          }
          return const _ShopSkeleton();
        }

        if (state.status == ProductStatus.failure) {
          return _ErrorView(message: state.errorMessage ?? 'Something went wrong');
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async =>
              context.read<ProductBloc>().add(const ProductsRequested()),
          child: CustomScrollView(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            slivers: [
              SliverAppBar(
                floating: true,
                snap: true,
                backgroundColor: AppColors.background,
                elevation: 0,
                scrolledUnderElevation: 0,
                toolbarHeight: 108,
                actions: const [
                  CartIconButton(),
                  SizedBox(width: 8),
                ],
                title: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Shop',
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(fontSize: 30),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (value) {
                          setState(() {});
                          _onSearchChanged(value);
                        },
                        style: YouvText.body(context),
                        decoration: InputDecoration(
                          hintText: 'Search products…',
                          hintStyle: YouvText.meta(context)?.copyWith(
                            color: AppColors.subText,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.subText,
                            size: 22,
                          ),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: AppColors.subText,
                                  ),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                    _onSearchChanged('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(YouvRadii.m),
                            borderSide:
                                const BorderSide(color: AppColors.hairline),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(YouvRadii.m),
                            borderSide:
                                const BorderSide(color: AppColors.hairline),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(YouvRadii.m),
                            borderSide:
                                const BorderSide(color: AppColors.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: 56,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    scrollDirection: Axis.horizontal,
                    itemCount: state.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final cat = state.categories[i];
                      final sel = cat == state.selectedCategory;
                      return GestureDetector(
                        onTap: () => context
                            .read<ProductBloc>()
                            .add(ProductCategoryChanged(cat)),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: sel ? AppColors.tint : Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.hairline),
                          ),
                          child: Text(
                            cat,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontSize: 13,
                                  fontWeight:
                                      sel ? FontWeight.w600 : FontWeight.w500,
                                  color: AppColors.text,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                  child: Text(
                    state.searchQuery.trim().isEmpty
                        ? '${state.totalMatching} products'
                        : '${state.totalMatching} result${state.totalMatching == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),

              if (state.visibleProducts.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
                      child: Text(
                        state.searchQuery.trim().isEmpty
                            ? 'No products in this category.'
                            : 'No products match "${state.searchQuery.trim()}".',
                        textAlign: TextAlign.center,
                        style: YouvText.meta(context)?.copyWith(
                          color: AppColors.subText,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                  sliver: SliverList.builder(
                    itemCount: state.visibleProducts.length,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ProductShowcaseRow(
                        product: state.visibleProducts[i],
                        flip: i.isOdd,
                      ),
                    ),
                  ),
                ),

              if (state.isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 120),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                )
              else if (state.hasMore && state.visibleProducts.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 120),
                    child: Center(
                      child: Text(
                        'Scroll for more',
                        style: YouvText.meta(context)?.copyWith(
                          color: AppColors.subText,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ProductShowcaseRow extends StatelessWidget {
  const _ProductShowcaseRow({required this.product, required this.flip});
  final ProductModel product;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final media = Container(
      height: 170,
      decoration: BoxDecoration(
        gradient: AppColors.softPinkGradient,
        borderRadius: BorderRadius.circular(YouvRadii.xl),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(YouvRadii.xl),
        child: product.image.isEmpty
            ? Center(
                child: Icon(
                  Icons.spa_outlined,
                  size: 56,
                  color: AppColors.text.withValues(alpha: 0.25),
                ),
              )
            : Image.network(
                product.image,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    Icons.spa_outlined,
                    size: 56,
                    color: AppColors.text.withValues(alpha: 0.25),
                  ),
                ),
              ),
      ),
    );

    final copy = Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.displayCategory,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: YouvText.meta(context)?.copyWith(
              color: AppColors.subText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            product.shortTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: YouvText.subtitle(context)?.copyWith(
              fontSize: 17,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Why: supports hydration + barrier.\nExpected results: 2–4 weeks.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: YouvText.meta(context),
          ),
          const Spacer(),
          Row(
            children: [
              Flexible(
                child: Text(
                  '₹ ${product.price.toStringAsFixed(0)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: YouvText.subtitle(context)?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _AddToCartSideButton(product: product),
            ],
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProductDetailsPage(product: product)),
      ),
      child: Container(
        constraints: const BoxConstraints(minHeight: 170),
        decoration: YouvSurfaces.card(radius: YouvRadii.xl),
        padding: const EdgeInsets.all(14),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: flip
                ? [
                    Expanded(child: copy),
                    const SizedBox(width: 12),
                    Expanded(child: media),
                  ]
                : [
                    Expanded(child: media),
                    const SizedBox(width: 12),
                    Expanded(child: copy),
                  ],
          ),
        ),
      ),
    );
  }
}

class _AddToCartSideButton extends StatelessWidget {
  const _AddToCartSideButton({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (prev, curr) {
        final wasIn = prev.items.any((i) => i.product.id == product.id);
        final isIn = curr.items.any((i) => i.product.id == product.id);
        return wasIn != isIn || prev.loading != curr.loading;
      },
      builder: (context, state) {
        final inCart = state.items.any((i) => i.product.id == product.id);
        final busy = state.loading;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 42,
          decoration: BoxDecoration(
            color: inCart ? AppColors.success : AppColors.primary,
            borderRadius: BorderRadius.circular(YouvRadii.m),
            border: inCart
                ? Border.all(color: AppColors.success.withValues(alpha: 0.2))
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(YouvRadii.m),
              onTap: busy
                  ? null
                  : () async {
                      if (inCart) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Already in cart'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        return;
                      }
                      await context.read<CartCubit>().addProduct(product);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text('${product.shortTitle} added to cart'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      inCart
                          ? Icons.check_rounded
                          : Icons.add_shopping_cart_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      inCart ? 'Added' : 'Add',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ShopSkeleton extends StatefulWidget {
  const _ShopSkeleton();

  @override
  State<_ShopSkeleton> createState() => _ShopSkeletonState();
}

class _ShopSkeletonState extends State<_ShopSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Widget _bone(double w, double h, double op, {double r = 8}) => Opacity(
        opacity: op,
        child: Container(
          width: w == -1 ? null : w,
          height: h == -1 ? null : h,
          decoration: BoxDecoration(
            color: AppColors.hairline,
            borderRadius: BorderRadius.circular(r),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final op = 0.5 + _anim.value * 0.35;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bone(200, 32, op),
              const SizedBox(height: 10),
              _bone(-1, 48, op, r: YouvRadii.m),
              const SizedBox(height: 14),
              Row(
                children: [
                  _bone(80, 34, op, r: 20),
                  const SizedBox(width: 8),
                  _bone(100, 34, op, r: 20),
                  const SizedBox(width: 8),
                  _bone(90, 34, op, r: 20),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  itemBuilder: (_, __) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _bone(-1, 198, op, r: 20),
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.pinkTint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.cloud_off_outlined,
                size: 34,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.subText,
                    fontSize: 14,
                  ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () =>
                  context.read<ProductBloc>().add(const ProductsRequested()),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
