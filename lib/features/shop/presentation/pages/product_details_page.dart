import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/navigation/shell_navigation.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../wishlist/presentation/cubit/wishlist_cubit.dart';
import '../../data/models/product_model.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key, required this.product});
  final ProductModel product;

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final PageController _pageCtrl;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final gallery = product.galleryImages;
    final description = product.description.trim();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F8),
      extendBodyBehindAppBar: true,
      bottomNavigationBar: _StickyCTA(product: product),
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _ImageHeroSection(
                  product: product,
                  images: gallery,
                  pageController: _pageCtrl,
                  imageIndex: _imageIndex,
                  onPageChanged: (i) => setState(() => _imageIndex = i),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: BlocBuilder<CartCubit, CartState>(
                        builder: (context, state) {
                          final match = state.items.where(
                            (it) => it.product.id == product.id,
                          );
                          final qty =
                              match.isNotEmpty ? match.first.quantity : 0;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _ProductHeader(product: product),
                              const SizedBox(height: 16),
                              if (product.showPrice) _PriceRow(product: product),
                              if (product.showPrice) const SizedBox(height: 20),
                              _InfoCard(
                                padding: const EdgeInsets.all(16),
                                child: _AttributeWrap(product: product),
                              ),
                              if (description.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                _InfoCard(
                                  padding: const EdgeInsets.all(16),
                                  child: _AboutSection(
                                    description: description,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              _InfoCard(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (product.unit.trim().isNotEmpty) ...[
                                      _SizeSection(
                                        label: product.unit.trim(),
                                      ),
                                      const SizedBox(height: 18),
                                      const _SectionDivider(),
                                      const SizedBox(height: 16),
                                    ],
                                    _QuantitySection(
                                      quantity: qty,
                                      onDecrease: qty > 0
                                          ? () => context
                                              .read<CartCubit>()
                                              .updateQuantity(
                                                product.id,
                                                qty - 1,
                                              )
                                          : null,
                                      onIncrease: () => context
                                          .read<CartCubit>()
                                          .addProduct(product),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          );
                        },
                      ),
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

class _ImageHeroSection extends StatelessWidget {
  const _ImageHeroSection({
    required this.product,
    required this.images,
    required this.pageController,
    required this.imageIndex,
    required this.onPageChanged,
  });

  final ProductModel product;
  final List<String> images;
  final PageController pageController;
  final int imageIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 430,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF9E6E9), Color(0xFFFCEFF1)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.25),
                  radius: 0.95,
                  colors: [
                    Colors.white.withValues(alpha: 0.7),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 56,
            child: _TopCircleButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          Positioned(
            right: 20,
            top: 56,
            child: Column(
              children: [
                const _TopCircleButton(icon: Icons.share_outlined),
                const SizedBox(height: 12),
                BlocBuilder<WishlistCubit, WishlistState>(
                  builder: (context, wish) {
                    final saved = wish.items.any((p) => p.id == product.id);
                    return _TopCircleButton(
                      icon: saved
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: saved ? AppColors.danger : null,
                      onTap: () {
                        context.read<WishlistCubit>().toggle(product);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text(
                                saved
                                    ? 'Removed from wishlist'
                                    : 'Added to wishlist',
                              ),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: images.isEmpty
                ? Center(
                    child: Icon(
                      Icons.spa_outlined,
                      size: 96,
                      color: AppColors.primary.withValues(alpha: 0.42),
                    ),
                  )
                : PageView.builder(
                    controller: pageController,
                    itemCount: images.length,
                    onPageChanged: onPageChanged,
                    itemBuilder: (context, i) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(24, 70, 24, 54),
                        child: Hero(
                          tag: 'product-${product.id}-$i',
                          child: Image.network(
                            images[i],
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.spa_outlined,
                              size: 96,
                              color: AppColors.primary.withValues(alpha: 0.42),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (images.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (i) {
                  final active = i == imageIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primaryDeep
                          : AppColors.primary.withValues(alpha: 0.22),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopCircleButton extends StatelessWidget {
  const _TopCircleButton({
    required this.icon,
    this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            size: 20,
            color: iconColor ?? AppColors.primaryDeep,
          ),
        ),
      ),
    );
  }
}

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final hasCategory = product.category.trim().isNotEmpty;
    final hasBrand = product.brand.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasCategory) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFFCEBED),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
            ),
            child: Text(
              product.displayCategory.toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDeep,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        Text(
          product.title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
            height: 1.25,
          ),
        ),
        if (hasBrand) ...[
          const SizedBox(height: 6),
          Text(
            product.brand,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.subText,
            ),
          ),
        ],
        if (product.tags.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: product.tags
                .map((tag) => _TagChip(label: tag))
                .toList(growable: false),
          ),
        ],
      ],
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF1F3),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryDeep,
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            '₹ ${product.price.toStringAsFixed(0)}',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDeep,
              height: 1,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFDF3F4),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
          ),
          child: Text(
            product.unit.trim().isNotEmpty ? product.unit.trim() : 'Product',
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppColors.subText,
            ),
          ),
        ),
      ],
    );
  }
}

class _AttributeWrap extends StatelessWidget {
  const _AttributeWrap({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final items = <({IconData icon, String text})>[
      if (product.brand.trim().isNotEmpty)
        (icon: Icons.verified_outlined, text: product.brand.trim()),
      if (product.sku.trim().isNotEmpty)
        (icon: Icons.qr_code_2_rounded, text: 'SKU ${product.sku.trim()}'),
      if (product.unit.trim().isNotEmpty)
        (icon: Icons.straighten_rounded, text: product.unit.trim()),
      if (product.displayCategory.isNotEmpty)
        (icon: Icons.category_outlined, text: product.displayCategory),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items
              .map(
                (item) => SizedBox(
                  width: cardWidth,
                  child: _AttributeTile(icon: item.icon, text: item.text),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _AttributeTile extends StatelessWidget {
  const _AttributeTile({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFFDF1F3),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.18),
              ),
            ),
            child: Icon(icon, size: 17, color: AppColors.primaryDeep),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: const Color(0xFFF1E4E6));
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.10)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SizeSection extends StatelessWidget {
  const _SizeSection({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Size',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
            color: const Color(0xFFFFF8F9),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDeep,
            ),
          ),
        ),
      ],
    );
  }
}

class _QuantitySection extends StatelessWidget {
  const _QuantitySection({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int quantity;
  final VoidCallback? onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final displayQty = quantity > 0 ? quantity : 1;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Quantity',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFECDCDD)),
          ),
          child: Row(
            children: [
              _QtyButton(
                icon: Icons.remove_rounded,
                onTap: onDecrease,
              ),
              Container(
                width: 42,
                alignment: Alignment.center,
                child: Text(
                  '$displayQty',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              _QtyButton(
                icon: Icons.add_rounded,
                onTap: onIncrease,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Icon(
          icon,
          size: 18,
          color: onTap == null
              ? AppColors.subText.withValues(alpha: 0.35)
              : AppColors.primaryDeep,
        ),
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.description});
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About Product',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: AppColors.subText,
            height: 1.65,
          ),
        ),
      ],
    );
  }
}

class _StickyCTA extends StatelessWidget {
  const _StickyCTA({required this.product});
  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Material(
        color: Colors.white,
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: BlocBuilder<CartCubit, CartState>(
            builder: (context, s) {
              final match =
                  s.items.where((it) => it.product.id == product.id);
              final qty = match.isNotEmpty ? match.first.quantity : 0;

          return Row(
            children: [
              if (product.showPrice)
                SizedBox(
                  width: 86,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Price',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.subText,
                        ),
                      ),
                      Text(
                        '₹ ${product.price.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ],
                  ),
                ),
              if (product.showPrice) const SizedBox(width: 14),
              Expanded(
                child: qty == 0
                    ? InkWell(
                        onTap: () {
                          context.read<CartCubit>().addProduct(product);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text('${product.shortTitle} added'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Ink(
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.shopping_bag_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Add to Cart',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Row(
                        children: [
                          Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDF3F4),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    AppColors.primary.withValues(alpha: 0.22),
                              ),
                            ),
                            child: Row(
                              children: [
                                _CtaStepBtn(
                                  icon: qty == 1
                                      ? Icons.delete_outline_rounded
                                      : Icons.remove_rounded,
                                  onTap: () => context
                                      .read<CartCubit>()
                                      .updateQuantity(product.id, qty - 1),
                                ),
                                SizedBox(
                                  width: 44,
                                  child: Center(
                                    child: Text(
                                      '$qty',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryDeep,
                                      ),
                                    ),
                                  ),
                                ),
                                _CtaStepBtn(
                                  icon: Icons.add_rounded,
                                  onTap: () => context
                                      .read<CartCubit>()
                                      .addProduct(product),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                ShellNavigation.goToCart();
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Ink(
                                height: 52,
                                decoration: BoxDecoration(
                                  gradient: AppColors.brandGradient,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text(
                                    'View Cart',
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CtaStepBtn extends StatelessWidget {
  const _CtaStepBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 52,
          child: Icon(icon, size: 20, color: AppColors.primaryDeep),
        ),
      ),
    );
  }
}
