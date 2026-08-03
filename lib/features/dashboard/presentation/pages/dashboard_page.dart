import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/cart_icon_button.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../shop/data/models/product_model.dart';
import '../../../shop/presentation/bloc/product_bloc.dart';
import '../../../shop/presentation/pages/product_details_page.dart';
import '../../../transactions/data/models/order_model.dart';
import '../../../transactions/presentation/cubit/order_cubit.dart';
import '../../../transactions/presentation/pages/order_details_page.dart';
import '../../../transactions/presentation/pages/transaction_history_page.dart';
import '../../data/models/banner_model.dart';
import '../../data/services/banner_api.dart';
import '../../skin_analysis_webview_page.dart';
import 'book_appointment_page.dart';
import 'service_details_page.dart';
import 'services_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.onNavigateToShop,
    this.onNavigateToAppointments,
  });
  final VoidCallback? onNavigateToShop;
  final VoidCallback? onNavigateToAppointments;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<BannerModel> _banners = const [];
  bool _bannersLoading = true;

  Future<void> _book(BuildContext context) async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
    );
  }

  Future<void> _loadBanners() async {
    final api = BannerApi(context.read<ApiClient>());
    final banners = await api.getBanners();
    if (!mounted) return;
    setState(() {
      _banners = banners;
      _bannersLoading = false;
    });
  }

  Future<void> _loadOrdersIfLoggedIn({String reason = 'dashboard'}) async {
    final auth = context.read<AuthCubit>().state;
    if (!auth.isLoggedIn) return;
    await context.read<OrderCubit>().loadOrders(reason: reason);
  }

  Future<void> _onRefresh() async {
    setState(() => _bannersLoading = true);
    context.read<ProductBloc>().add(const ProductsRequested());
    await Future.wait([
      _loadBanners(),
      _loadOrdersIfLoggedIn(reason: 'pull-refresh'),
    ]);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadBanners();
      _loadOrdersIfLoggedIn(reason: 'dashboard-open');
      final products = context.read<ProductBloc>();
      if (products.state.status == ProductStatus.initial) {
        products.add(const ProductsRequested());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocListener<AuthCubit, AuthState>(
          listenWhen: (prev, curr) =>
              !prev.isLoggedIn && curr.isLoggedIn,
          listener: (context, _) {
            _loadOrdersIfLoggedIn(reason: 'auth-login');
          },
          child: RefreshIndicator(
          color: AppColors.primaryDeep,
          onRefresh: _onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello User,',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: YouvText.display(context)
                                  ?.copyWith(fontSize: 34, height: 1.0),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Welcome to your dashboard',
                              style: YouvText.meta(context)?.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: AppColors.subText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      CartIconButton(
                        backgroundColor: Colors.white,
                        iconColor: AppColors.text,
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: _QuickActions(
                    onProducts: widget.onNavigateToShop,
                    onAppointments: widget.onNavigateToAppointments ??
                        () => _book(context),
                    onSkinAnalysis: () async {
                      const url = 'https://akumentis.youv.ai/';

                      if (kIsWeb) {
                        await launchUrl(
                          Uri.parse(url),
                          webOnlyWindowName: '_self',
                        );
                      } else {
                        if (!context.mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SkinAnalysisWebViewPage(),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _PromotionalBannerSection(
                  banners: _banners,
                  loading: _bannersLoading,
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: _OurServicesSection(
                    onSeeAll: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ServicesPage(),
                        ),
                      );
                    },
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: _RecentOrdersSection(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Trending products',
                          style: YouvText.subtitle(context)
                              ?.copyWith(fontSize: 17),
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onNavigateToShop,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Text(
                            'Shop',
                            style: YouvText.meta(context)?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.subText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                sliver: BlocBuilder<ProductBloc, ProductState>(
                  builder: (context, state) {
                    if (state.status == ProductStatus.loading ||
                        state.status == ProductStatus.initial) {
                      return const SliverToBoxAdapter(
                        child: _TrendingSkeleton(),
                      );
                    }
                    if (state.status == ProductStatus.failure) {
                      return SliverToBoxAdapter(
                        child: Container(
                          decoration: YouvSurfaces.card(radius: YouvRadii.l),
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            state.errorMessage ?? 'Couldn’t load products.',
                            style: YouvText.meta(context),
                          ),
                        ),
                      );
                    }

                    final items =
                        state.allProducts.take(4).toList(growable: false);
                    if (items.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Container(
                          decoration: YouvSurfaces.card(radius: YouvRadii.l),
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No products yet.',
                            style: YouvText.meta(context),
                          ),
                        ),
                      );
                    }

                    return SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, i) => _TrendingRow(
                        title: items[i].shortTitle,
                        category: items[i].displayCategory,
                        price: items[i].price,
                        imageUrl: items[i].image,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailsPage(product: items[i]),
                          ),
                        ),
                      ),
                    );
                  },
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

class _SignatureRing extends StatefulWidget {
  const _SignatureRing({required this.score, required this.metrics});
  final int score;
  final List<_MiniMetric> metrics;

  @override
  State<_SignatureRing> createState() => _SignatureRingState();
}

class _SignatureRingState extends State<_SignatureRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final size = c.biggest.shortestSide.clamp(220.0, 340.0).toDouble();
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final glow = 0.08 + (0.05 * (0.5 + 0.5 * (1 - (2 * (t - 0.5)).abs())));
            return Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.aiGold.withValues(alpha: glow),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 1.0],
                    ),
                  ),
                ),
                SizedBox(
                  width: size,
                  height: size,
                  child: CircularProgressIndicator(
                    value: widget.score / 100,
                    strokeWidth: 10,
                    backgroundColor: AppColors.hairline,
                    valueColor: const AlwaysStoppedAnimation(AppColors.aiGold),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${widget.score}',
                      style: YouvText.display(context)?.copyWith(
                        fontSize: 56,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Skin Score',
                      style: YouvText.meta(context)?.copyWith(
                        color: AppColors.subText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: size * 0.72,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 10,
                        runSpacing: 10,
                        children: widget.metrics
                            .map((m) => _MetricChip(metric: m))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.metric});
  final _MiniMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(YouvRadii.pill),
        border: Border.all(color: AppColors.hairline, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              value: metric.value,
              strokeWidth: 3,
              backgroundColor: AppColors.hairline,
              valueColor: const AlwaysStoppedAnimation(AppColors.aiGold),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            metric.label,
            style: YouvText.meta(context)?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric {
  const _MiniMetric(this.label, this.value);
  final String label;
  final double value;
}

class AiScanPage extends StatelessWidget {
  const AiScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDeep,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Skin analysis',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 30,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Align your face within the frame.\nSoft light works best.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                          width: 1,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Align(
                            alignment: Alignment.center,
                            child: Container(
                              width: 150,
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.aiGold.withValues(alpha: 0.7),
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.15),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  'Processing is on-device. Your images are private.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Colors.white.withValues(alpha: 0.80),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.circle, color: AppColors.primaryDeep),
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

/// Recent orders with shipping details + status (logged-in users).
class _RecentOrdersSection extends StatelessWidget {
  const _RecentOrdersSection();

  Future<void> _openOrder(BuildContext context, OrderModel order) async {
    final id = order.detailId;
    if (id <= 0) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailsPage(
          orderId: id,
          preview: order,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthCubit>().state.isLoggedIn;
    if (!loggedIn) return const SizedBox.shrink();

    return BlocBuilder<OrderCubit, OrderState>(
      builder: (context, state) {
        final recent = state.orders.take(3).toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent orders',
                    style: YouvText.subtitle(context)?.copyWith(fontSize: 17),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TransactionHistoryPage(),
                      ),
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Text(
                      'View all',
                      style: YouvText.meta(context)?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.subText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (state.loading && recent.isEmpty)
              ...List.generate(
                2,
                (_) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    height: 108,
                    decoration: YouvSurfaces.inset(radius: YouvRadii.l),
                  ),
                ),
              )
            else if (recent.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: YouvSurfaces.inset(radius: YouvRadii.l),
                child: Text(
                  state.error != null
                      ? 'Couldn’t load orders.'
                      : 'No recent orders yet.',
                  style: YouvText.meta(context)?.copyWith(
                    color: AppColors.subText,
                  ),
                ),
              )
            else
              ...recent.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _RecentOrderCard(
                    order: order,
                    onTap: () => _openOrder(context, order),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  const _RecentOrderCard({
    required this.order,
    required this.onTap,
  });

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shippingStatus = order.shippingStatus.trim().isNotEmpty
        ? order.shippingStatusLabel
        : order.statusLabel;
    final shippingAddress = order.shippingAddressDisplay;
    final shippingDetails = order.shippingDetails.trim();
    final itemCount = order.itemCount > 0
        ? order.itemCount
        : order.items.fold<int>(0, (s, p) => s + p.quantity);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(YouvRadii.l),
      child: Container(
        decoration: YouvSurfaces.card(
          radius: YouvRadii.l,
          shadows: context.youv.shadowSoft,
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    color: AppColors.primaryDeep,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.displayTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (order.formattedDate.isNotEmpty)
                            order.formattedDate,
                          if (itemCount > 0)
                            '$itemCount item${itemCount == 1 ? '' : 's'}',
                        ].join(' · '),
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 12,
                          color: AppColors.subText,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: order.isCompleted
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(YouvRadii.pill),
                    border: Border.all(
                      color: order.isCompleted
                          ? AppColors.primary.withValues(alpha: 0.35)
                          : AppColors.hairline,
                    ),
                  ),
                  child: Text(
                    shippingStatus,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: order.isCompleted
                          ? AppColors.darkRose
                          : AppColors.subText,
                    ),
                  ),
                ),
              ],
            ),
            if (shippingAddress.isNotEmpty || shippingDetails.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shipping',
                      style: YouvText.meta(context)?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.subText,
                      ),
                    ),
                    if (shippingAddress.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        shippingAddress,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (shippingDetails.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        shippingDetails,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 12,
                          color: AppColors.subText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  '₹ ${order.total.toStringAsFixed(0)}',
                  style: YouvText.meta(context)?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.deepBrick,
                  ),
                ),
                const SizedBox(width: 10),
                if (order.paymentModeLabel.isNotEmpty &&
                    order.paymentModeLabel != 'Not available')
                  Text(
                    order.paymentModeLabel,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 11,
                      color: AppColors.subText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const Spacer(),
                Text(
                  'Details',
                  style: YouvText.meta(context)?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDeep,
                    fontSize: 12,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.primaryDeep,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Promotional banner carousel. Hidden entirely when [banners] is empty.
class _PromotionalBannerSection extends StatefulWidget {
  const _PromotionalBannerSection({
    required this.banners,
    this.loading = false,
  });

  final List<BannerModel> banners;
  final bool loading;

  @override
  State<_PromotionalBannerSection> createState() =>
      _PromotionalBannerSectionState();
}

class _PromotionalBannerSectionState extends State<_PromotionalBannerSection> {
  int _page = 0;

  Future<void> _openLink(String link) async {
    final url = link.trim();
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Container(
          height: 168,
          decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
        ),
      );
    }

    if (widget.banners.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        children: [
          SizedBox(
            height: 168,
            width: double.infinity,
            child: PageView.builder(
              itemCount: widget.banners.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) {
                final banner = widget.banners[i];
                return GestureDetector(
                  onTap: () => _openLink(banner.linkUrl),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(YouvRadii.xl),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          banner.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.image_outlined,
                              color: AppColors.subText,
                            ),
                          ),
                        ),
                        if (banner.title.isNotEmpty ||
                            banner.description.isNotEmpty)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.55),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (banner.title.isNotEmpty)
                                    Text(
                                      banner.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: YouvText.subtitle(context)
                                          ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  if (banner.description.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      banner.description,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: YouvText.meta(context)?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.85,
                                        ),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.banners.length > 1) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.banners.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: YouvMotion.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primaryDeep
                        : AppColors.hairline,
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}

class _OurServicesSection extends StatefulWidget {
  const _OurServicesSection({
    required this.onSeeAll,
  });

  final VoidCallback onSeeAll;

  @override
  State<_OurServicesSection> createState() => _OurServicesSectionState();
}

class _OurServicesSectionState extends State<_OurServicesSection> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    if (pos.pixels >= pos.maxScrollExtent - 80) {
      context.read<ProductBloc>().add(const ProductServicesLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        final services = state.visibleServices;
        final total = state.allServices.length;

        if (state.status != ProductStatus.loading &&
            state.status != ProductStatus.initial &&
            total == 0) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Our services',
                    style: YouvText.subtitle(context)?.copyWith(fontSize: 17),
                  ),
                ),
                if (total > 0)
                  GestureDetector(
                    onTap: widget.onSeeAll,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Text(
                        'See all',
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.subText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (state.status == ProductStatus.loading ||
                state.status == ProductStatus.initial)
              SizedBox(
                height: 118,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 3,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, _) => Container(
                    width: 160,
                    decoration: YouvSurfaces.inset(radius: YouvRadii.m),
                  ),
                ),
              )
            else
              SizedBox(
                height: 118,
                child: ListView.separated(
                  controller: _scrollCtrl,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: services.length +
                      (state.isLoadingMoreServices ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    if (i >= services.length) {
                      return const SizedBox(
                        width: 48,
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      );
                    }
                    return _ServiceCard(
                      service: services[i],
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ServiceDetailsPage(service: services[i]),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onTap});

  final ProductModel service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(YouvRadii.m),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(10),
        decoration: YouvSurfaces.card(
          radius: YouvRadii.m,
          shadows: context.youv.shadowSoft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: service.image.isEmpty
                    ? const Icon(Icons.spa_outlined,
                        size: 18, color: AppColors.text)
                    : Image.network(
                        service.image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.spa_outlined,
                          size: 18,
                          color: AppColors.text,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              service.shortTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: YouvText.meta(context)?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            const Spacer(),
            if (service.price > 0)
              Text(
                '₹ ${service.price.toStringAsFixed(0)}',
                style: YouvText.meta(context)?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepBrick,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onProducts,
    required this.onAppointments,
    required this.onSkinAnalysis,
  });

  final VoidCallback? onProducts;
  final VoidCallback onAppointments;
  final VoidCallback onSkinAnalysis;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: _QuickActionTile(
              icon: Icons.storefront_outlined,
              label: 'Products',
              onTap: onProducts,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickActionTile(
              icon: Icons.calendar_month_outlined,
              label: 'Appointment',
              onTap: onAppointments,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _QuickActionTile(
              icon: Icons.auto_awesome_outlined,
              label: 'Skin analysis',
              onTap: onSkinAnalysis,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(YouvRadii.l),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(YouvRadii.s),
                border: Border.all(color: AppColors.hairline),
              ),
              child: Icon(icon, color: AppColors.text, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: YouvText.meta(context)?.copyWith(
                fontSize: 11,
                height: 1.15,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendingRow extends StatelessWidget {
  const _TrendingRow({
    required this.title,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String category;
  final double price;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(YouvRadii.l),
      child: Container(
        decoration: YouvSurfaces.card(
          radius: YouvRadii.l,
          shadows: context.youv.shadowSoft,
        ),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.softPinkGradient,
                borderRadius: BorderRadius.circular(YouvRadii.s),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(YouvRadii.s),
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.spa_outlined,
                    size: 22,
                    color: AppColors.text.withValues(alpha: 0.25),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.subText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: YouvText.subtitle(context)?.copyWith(
                      fontSize: 13,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹ ${price.toStringAsFixed(0)}',
                    style: YouvText.subtitle(context)?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: AppColors.subText, size: 18),
          ],
        ),
      ),
    );
  }
}

class _TrendingSkeleton extends StatelessWidget {
  const _TrendingSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget bone(double h) => Container(
          height: h,
          decoration: BoxDecoration(
            color: AppColors.hairline,
            borderRadius: BorderRadius.circular(YouvRadii.xl),
          ),
        );
    return Column(
      children: [
        bone(72),
        const SizedBox(height: 8),
        bone(72),
      ],
    );
  }
}
