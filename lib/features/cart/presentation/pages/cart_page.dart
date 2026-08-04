import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../../core/utils/network_image_url.dart';
import '../../../auth/auth_gate.dart';
import '../../../checkout/presentation/pages/checkout_page.dart';
import '../../../dashboard/data/models/banner_model.dart';
import '../../../dashboard/data/models/offer_model.dart';
import '../../../dashboard/data/services/banner_api.dart';
import '../../../dashboard/data/services/offer_api.dart';
import '../../../dashboard/presentation/pages/banner_details_page.dart';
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
  List<BannerModel> _banners = const [];
  List<OfferModel> _promoOffers = const [];
  bool _promosLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchCart();
        _loadPromos();
      });
    }
  }

  @override
  void didUpdateWidget(covariant CartPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _fetchCart();
      _loadPromos();
    }
  }

  void _fetchCart() {
    if (!mounted || !widget.isActive) return;
    context.read<CartCubit>().fetchCart();
  }

  Future<void> _loadPromos() async {
    if (!mounted) return;
    setState(() => _promosLoading = true);
    final client = context.read<ApiClient>();
    final results = await Future.wait([
      BannerApi(client).getBanners(),
      OfferApi(client).getOffers(),
    ]);
    if (!mounted) return;
    setState(() {
      _banners = results[0] as List<BannerModel>;
      _promoOffers = results[1] as List<OfferModel>;
      _promosLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.loading && state.items.isEmpty) {
          return const _CartShimmer();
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
          banners: _banners,
          promoOffers: _promoOffers,
          promosLoading: _promosLoading,
          onRefresh: () async {
            await Future.wait([
              context.read<CartCubit>().fetchCart(),
              _loadPromos(),
            ]);
          },
        );
      },
    );
  }
}

// ─── Shimmer ──────────────────────────────────────────────────────────────────

class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox({
    required this.height,
    this.width,
    this.radius = 14,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + 2 * _ctrl.value, 0),
              end: Alignment(1.0 + 2 * _ctrl.value, 0),
              colors: const [
                Color(0xFFF3D6DA),
                Color(0xFFFFF0F2),
                Color(0xFFF3D6DA),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CartShimmer extends StatelessWidget {
  const _CartShimmer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F2),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ShimmerBox(height: 28, width: 140, radius: 8),
                      SizedBox(height: 8),
                      _ShimmerBox(height: 14, width: 80, radius: 6),
                    ],
                  ),
                ),
                _ShimmerBox(height: 40, width: 40, radius: 12),
                SizedBox(width: 8),
                _ShimmerBox(height: 40, width: 40, radius: 12),
              ],
            ),
            const SizedBox(height: 20),
            const _ShimmerBox(height: 72, radius: 18),
            const SizedBox(height: 16),
            const _ShimmerBox(height: 120, radius: 18),
            const SizedBox(height: 16),
            ...List.generate(
              3,
              (_) => const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: _ShimmerBox(height: 110, radius: 18),
              ),
            ),
            const SizedBox(height: 8),
            const _ShimmerBox(height: 72, radius: 18),
            const SizedBox(height: 16),
            const _ShimmerBox(height: 160, radius: 18),
          ],
        ),
      ),
    );
  }
}

// ─── Error / Empty ────────────────────────────────────────────────────────────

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
      backgroundColor: const Color(0xFFFFF0F2),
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
              Text('Couldn’t load cart', style: YouvText.title(context)),
              const SizedBox(height: 8),
              Text(
                message,
                style:
                    YouvText.meta(context)?.copyWith(color: AppColors.subText),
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

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({this.onBrowseShop});

  final VoidCallback? onBrowseShop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F2),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'My Cart',
                style: YouvText.display(context)?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep,
                ),
              ),
              Text(
                '0 items',
                style: YouvText.meta(context)?.copyWith(
                  color: AppColors.subText,
                ),
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(36),
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    size: 48,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Your bag is empty',
                textAlign: TextAlign.center,
                style: YouvText.title(context)?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'Add products to see offers, free shipping progress, and checkout here.',
                textAlign: TextAlign.center,
                style: YouvText.meta(context)?.copyWith(
                  color: AppColors.subText,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 28),
              YouvPrimaryButton(
                label: 'Discover products',
                onTap: onBrowseShop,
                trailing: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Main cart content ────────────────────────────────────────────────────────

class _CartContent extends StatefulWidget {
  const _CartContent({
    required this.state,
    required this.banners,
    required this.promoOffers,
    required this.promosLoading,
    required this.onRefresh,
  });

  final CartState state;
  final List<BannerModel> banners;
  final List<OfferModel> promoOffers;
  final bool promosLoading;
  final Future<void> Function() onRefresh;

  @override
  State<_CartContent> createState() => _CartContentState();
}

class _CartContentState extends State<_CartContent> {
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
    final navClearance = media.padding.bottom + 96;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F2),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: _CartHeader(
                itemCount: state.totalItems,
                onClear: () => context.read<CartCubit>().clear(),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryDeep,
                onRefresh: widget.onRefresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    if (state.hasShippingInfo) ...[
                      _FreeShippingCard(info: state.shippingInfo!),
                      const SizedBox(height: 14),
                    ],
                    _PromoBannerSection(
                      banners: widget.banners,
                      offers: widget.promoOffers,
                      loading: widget.promosLoading,
                    ),
                    const SizedBox(height: 14),
                    _CartItemsGroup(items: state.items),
                    if (state.hasOffers) ...[
                      const SizedBox(height: 14),
                      _CouponCard(state: state),
                      const SizedBox(height: 14),
                      _CartOffersSection(state: state),
                    ],
                    const SizedBox(height: 14),
                    _BillDetailsCard(state: state),
                  ],
                ),
              ),
            ),
            _CheckoutBar(
              total: state.orderTotal,
              bottomInset: navClearance,
              onCheckout: _checkout,
            ),
          ],
        ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({
    required this.itemCount,
    required this.onClear,
  });

  final int itemCount;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Cart',
                style: YouvText.display(context)?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$itemCount item${itemCount == 1 ? '' : 's'}',
                style: YouvText.meta(context)?.copyWith(
                  color: AppColors.subText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        _HeaderIconBtn(
          icon: Icons.favorite_border_rounded,
          onTap: () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Wishlist coming soon'),
                  duration: Duration(seconds: 1),
                ),
              );
          },
        ),
        const SizedBox(width: 6),
        _HeaderIconBtn(
          icon: Icons.delete_outline_rounded,
          onTap: onClear,
        ),
      ],
    );
  }
}

class _HeaderIconBtn extends StatelessWidget {
  const _HeaderIconBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primaryDeep.withValues(alpha: 0.35)),
          ),
          child: Icon(icon, color: AppColors.primaryDeep, size: 22),
        ),
      ),
    );
  }
}

class _FreeShippingCard extends StatelessWidget {
  const _FreeShippingCard({required this.info});

  final CartShippingInfo info;

  @override
  Widget build(BuildContext context) {
    final unlocked = info.isFree ||
        (info.remaining != null && info.remaining! <= 0);
    final remaining = (info.remaining ?? 0).clamp(0.0, double.infinity);
    double progress;
    if (info.progress != null) {
      progress = info.progress! > 1
          ? (info.progress! / 100).clamp(0.0, 1.0)
          : info.progress!.clamp(0.0, 1.0);
    } else if (info.threshold != null && info.threshold! > 0) {
      final spent = info.threshold! - remaining;
      progress = (spent / info.threshold!).clamp(0.0, 1.0);
    } else {
      progress = unlocked ? 1 : 0;
    }

    final message = info.message.trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                size: 20,
                color: AppColors.primaryDeep,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: message.isNotEmpty
                    ? Text(
                        message,
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                          fontSize: 13,
                        ),
                      )
                    : Text.rich(
                        TextSpan(
                          style: YouvText.meta(context)?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                            fontSize: 13,
                          ),
                          children: unlocked
                              ? const [
                                  TextSpan(text: 'You’ve unlocked '),
                                  TextSpan(
                                    text: 'FREE',
                                    style: TextStyle(
                                      color: Color(0xFFC44D4D),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  TextSpan(text: ' shipping'),
                                ]
                              : [
                                  const TextSpan(text: 'You are ₹'),
                                  TextSpan(
                                    text: remaining.toStringAsFixed(0),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(text: ' away from '),
                                  const TextSpan(
                                    text: 'FREE',
                                    style: TextStyle(
                                      color: Color(0xFFC44D4D),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const TextSpan(text: ' shipping'),
                                ],
                        ),
                      ),
              ),
            ],
          ),
          if (info.threshold != null || info.progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: unlocked ? 1 : progress,
                minHeight: 7,
                backgroundColor: const Color(0xFFF8E0E3),
                color: AppColors.primaryDeep,
              ),
            ),
            if (!unlocked && remaining > 0) ...[
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '₹${remaining.toStringAsFixed(0)}',
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.subText,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _PromoBannerSection extends StatelessWidget {
  const _PromoBannerSection({
    required this.banners,
    required this.offers,
    required this.loading,
  });

  final List<BannerModel> banners;
  final List<OfferModel> offers;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 120,
        child: _ShimmerBox(height: 120, radius: 18),
      );
    }

    final hasBanners = banners.isNotEmpty;
    final hasOffers = offers.isNotEmpty;
    if (!hasBanners && !hasOffers) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Offers for you',
          style: YouvText.subtitle(context)?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDeep,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hasBanners ? banners.length : offers.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              if (hasBanners) {
                final b = banners[i];
                return _PromoBannerCard(
                  imageUrl: b.imageUrl,
                  title: b.title.isNotEmpty ? b.title : 'Special offer',
                  subtitle: b.description,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BannerDetailsPage(banner: b),
                    ),
                  ),
                );
              }
              final o = offers[i];
              return _PromoBannerCard(
                imageUrl: o.imageUrl,
                title: o.title.isNotEmpty ? o.title : 'Offer',
                subtitle: o.discountLabel.isNotEmpty
                    ? o.discountLabel
                    : o.description,
                badge: o.couponCode.isNotEmpty ? o.couponCode : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  const _PromoBannerCard({
    required this.imageUrl,
    required this.title,
    this.subtitle = '',
    this.badge,
    this.onTap,
  });

  final String imageUrl;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: 260,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.white,
            border: Border.all(color: AppColors.hairline),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imageUrl.isNotEmpty)
                  Image.network(
                    normalizeNetworkImageUrl(imageUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Container(color: AppColors.tint),
                  )
                else
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFF5C4C8), Color(0xFFFFF5F6)],
                      ),
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.55),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (badge != null && badge!.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            badge!,
                            style: YouvText.meta(context)?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      if (subtitle.trim().isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: YouvText.meta(context)?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 11,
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

class _CartItemsGroup extends StatelessWidget {
  const _CartItemsGroup({required this.items});

  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, color: Color(0xFFEFE0E2)),
            _CartItemRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final sizeLabel = product.displayCategory.trim().isNotEmpty
        ? product.displayCategory
        : 'In stock';

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 72,
              height: 72,
              color: AppColors.tint,
              child: product.image.isEmpty
                  ? const Icon(Icons.spa_outlined, color: AppColors.primaryDeep)
                  : product.image.startsWith('assets/')
                      ? Image.asset(product.image, fit: BoxFit.cover)
                      : Image.network(
                          product.image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.spa_outlined,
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        product.shortTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () =>
                          context.read<CartCubit>().removeCartItem(item),
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.subText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  sizeLabel,
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2E7D32),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'In stock',
                      style: YouvText.meta(context)?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
                if (item.appliedOffer != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    item.appliedOffer!.title,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    _QtyControl(item: item),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹ ${item.displayLineTotal.toStringAsFixed(0)}',
                          style: YouvText.meta(context)?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                        if (item.quantity > 1)
                          Text(
                            '(₹${item.displayUnitPrice.toStringAsFixed(0)} each)',
                            style: YouvText.meta(context)?.copyWith(
                              fontSize: 10,
                              color: AppColors.subText,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8EB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: Icons.remove_rounded,
            onTap: () => context.read<CartCubit>().updateQuantity(
                  item.product.id,
                  item.quantity - 1,
                ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '${item.quantity}',
              style: YouvText.meta(context)?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDeep,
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 32,
        height: 34,
        child: Icon(icon, size: 16, color: AppColors.primaryDeep),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final topOffer = state.availableOffers.isNotEmpty
        ? state.availableOffers.first
        : state.appliedOffers.first;

    final subtitle = topOffer.couponCode.isNotEmpty
        ? 'Code: ${topOffer.couponCode}'
        : (topOffer.discountLabel.isNotEmpty
            ? topOffer.discountLabel
            : (topOffer.description.isNotEmpty
                ? topOffer.description
                : 'Offer from your cart'));

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.confirmation_number_outlined,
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
                  topOffer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: YouvText.meta(context)?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDeep,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: topOffer.isApplied
                  ? const Color(0xFF2E7D32).withValues(alpha: 0.12)
                  : const Color(0xFFFDE8EB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              topOffer.isApplied ? 'Applied' : 'Available',
              style: YouvText.meta(context)?.copyWith(
                fontWeight: FontWeight.w800,
                color: topOffer.isApplied
                    ? const Color(0xFF2E7D32)
                    : AppColors.primaryDeep,
                fontSize: 13,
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
    final offers = <CartOfferModel>[
      ...state.appliedOffers,
      ...state.availableOffers.where(
        (o) => !state.appliedOffers.any((a) => a.id == o.id),
      ),
    ];
    if (offers.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Offer details',
            style: YouvText.meta(context)?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 10),
          ...offers.map(
            (offer) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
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
            ? const Color(0xFF2E7D32).withValues(alpha: 0.08)
            : AppColors.tint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            applied ? Icons.check_circle_rounded : Icons.local_offer_outlined,
            size: 18,
            color: applied ? const Color(0xFF2E7D32) : AppColors.primaryDeep,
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
                  ),
                ),
                if (offer.discountLabel.isNotEmpty)
                  Text(
                    offer.discountLabel,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 12,
                      color: AppColors.subText,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            applied ? 'Applied' : 'Available',
            style: YouvText.meta(context)?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: applied ? const Color(0xFF2E7D32) : AppColors.primaryDeep,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillDetailsCard extends StatelessWidget {
  const _BillDetailsCard({required this.state});

  final CartState state;

  @override
  Widget build(BuildContext context) {
    final shipping = state.delivery;
    final discount = state.discountTotal;
    final showShipping = state.showShippingInBill;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          _BillRow(
            label: 'Subtotal (${state.totalItems} items)',
            value: '₹${state.subTotal.toStringAsFixed(0)}',
          ),
          if (discount > 0) ...[
            const _BillDivider(),
            _BillRow(
              label: 'Discount',
              value: '- ₹${discount.toStringAsFixed(0)}',
              valueColor: const Color(0xFF2E7D32),
            ),
          ],
          if (state.tax > 0) ...[
            const _BillDivider(),
            _BillRow(
              label: 'Tax (GST)',
              value: '₹${state.tax.toStringAsFixed(0)}',
            ),
          ],
          if (showShipping) ...[
            const _BillDivider(),
            _BillRow(
              label: 'Shipping',
              value: shipping <= 0 ? 'FREE' : '₹${shipping.toStringAsFixed(0)}',
              valueColor: shipping <= 0 ? const Color(0xFF2E7D32) : null,
            ),
          ],
          const _BillDivider(),
          _BillRow(
            label: 'Total',
            value: '₹${state.orderTotal.toStringAsFixed(0)}',
            emphasize: true,
          ),
          if (discount > 0) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.sell_rounded,
                    size: 16,
                    color: Color(0xFF2E7D32),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'You saved ₹${discount.toStringAsFixed(0)} on this order',
                      style: YouvText.meta(context)?.copyWith(
                        color: const Color(0xFF2E7D32),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BillDivider extends StatelessWidget {
  const _BillDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Divider(height: 1, color: Color(0xFFEFE0E2)),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: YouvText.meta(context)?.copyWith(
              fontSize: emphasize ? 15 : 13,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
              color: AppColors.primaryDeep,
            ),
          ),
        ),
        Text(
          value,
          style: YouvText.meta(context)?.copyWith(
            fontSize: emphasize ? 18 : 13,
            fontWeight: FontWeight.w800,
            color: valueColor ?? AppColors.primaryDeep,
          ),
        ),
      ],
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({
    required this.total,
    required this.bottomInset,
    required this.onCheckout,
  });

  final double total;
  final double bottomInset;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryDeep,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              onPressed: onCheckout,
              child: Row(
                children: [
                  Text(
                    '₹${total.toStringAsFixed(0)}',
                    style: YouvText.meta(context)?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Proceed to Checkout',
                    style: YouvText.meta(context)?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: AppColors.subText.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 6),
              Text(
                'Secure checkout',
                style: YouvText.meta(context)?.copyWith(
                  fontSize: 11,
                  color: AppColors.subText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
