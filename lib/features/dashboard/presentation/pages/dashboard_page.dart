import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/cart_icon_button.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../../core/utils/network_image_url.dart';
import '../../../auth/auth_gate.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../shop/presentation/bloc/product_bloc.dart';
import '../../../shop/presentation/pages/product_details_page.dart';
import '../../../transactions/data/models/order_model.dart';
import '../../../transactions/presentation/cubit/order_cubit.dart';
import '../../../transactions/presentation/pages/order_details_page.dart';
import '../../../transactions/presentation/pages/transaction_history_page.dart';
import '../../data/models/banner_model.dart';
import '../../data/models/offer_model.dart';
import '../../data/models/upcoming_appointment_model.dart';
import '../../data/services/banner_api.dart';
import '../../data/services/offer_api.dart';
import '../../data/services/upcoming_appointment_api.dart';
import '../../skin_analysis_webview_page.dart';
import '../../../notifications/presentation/pages/notifications_page.dart';
import 'banner_details_page.dart';
import 'book_appointment_page.dart';
import 'offers_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.onNavigateToShop,
    this.onNavigateToAppointments,
    this.onNavigateToVideo,
  });
  final VoidCallback? onNavigateToShop;
  final VoidCallback? onNavigateToAppointments;
  final VoidCallback? onNavigateToVideo;


  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _scrollCtrl = ScrollController();
  final _offerKey = GlobalKey();
  List<BannerModel> _banners = const [];
  bool _bannersLoading = true;
  List<OfferModel> _dashboardOffers = const [];
  bool _offersLoading = true;
  List<UpcomingAppointmentModel> _upcomingAppointments = const [];

  Future<void> _book(BuildContext context) async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
    );
  }

  Future<void> _openSkinAnalysis(BuildContext context) async {
    const url = 'https://akumentis.youv.ai/';
    if (kIsWeb) {
      await launchUrl(Uri.parse(url), webOnlyWindowName: '_self');
      return;
    }
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SkinAnalysisWebViewPage()),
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

  Future<void> _loadDashboardOffers() async {
    final api = OfferApi(context.read<ApiClient>());
    final offers = await api.getDashboardOffers();
    if (!mounted) return;
    final flagged = offers.where((o) => o.showOnDashboard).toList(growable: false);
    setState(() {
      _dashboardOffers = flagged.isNotEmpty ? flagged : offers;
      _offersLoading = false;
    });
  }

  Future<void> _loadOrdersIfLoggedIn({String reason = 'dashboard'}) async {
    final auth = context.read<AuthCubit>().state;
    if (!auth.isLoggedIn) return;
    await context.read<OrderCubit>().loadRecentOrders(reason: reason);
  }

  Future<void> _loadUpcomingAppointments({String reason = 'dashboard'}) async {
    final auth = context.read<AuthCubit>().state;
    if (!auth.isLoggedIn) {
      if (!mounted) return;
      setState(() {
        _upcomingAppointments = const [];
      });
      return;
    }

    final api = UpcomingAppointmentApi(context.read<ApiClient>());
    final items = await api.getUpcoming();
    if (!mounted) return;
    setState(() {
      _upcomingAppointments = items;
    });
  }

  Future<void> _onRefresh() async {
    setState(() {
      _bannersLoading = true;
      _offersLoading = true;
    });
    context.read<ProductBloc>().add(const ProductsRequested());
    await Future.wait([
      _loadBanners(),
      _loadDashboardOffers(),
      _loadOrdersIfLoggedIn(reason: 'pull-refresh'),
      _loadUpcomingAppointments(reason: 'pull-refresh'),
    ]);
  }

  void _showOfferDetails(OfferModel offer) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DashboardOfferDetailsSheet(offer: offer),
    );
  }

  void _scrollToOffers() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const OffersPage()),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadBanners();
      _loadDashboardOffers();
      _loadOrdersIfLoggedIn(reason: 'dashboard-open');
      _loadUpcomingAppointments(reason: 'dashboard-open');
      final products = context.read<ProductBloc>();
      if (products.state.status == ProductStatus.initial) {
        products.add(const ProductsRequested());
      }
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocListener<AuthCubit, AuthState>(
          listenWhen: (prev, curr) => !prev.isLoggedIn && curr.isLoggedIn,
          listener: (context, _) {
            _loadOrdersIfLoggedIn(reason: 'auth-login');
            _loadUpcomingAppointments(reason: 'auth-login');
          },
          child: RefreshIndicator(
            color: AppColors.primaryDeep,
            onRefresh: _onRefresh,
            child: CustomScrollView(
              controller: _scrollCtrl,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
                    child: const _TopBar(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, auth) {
                        final name = auth.name.trim().isEmpty
                            ? 'User'
                            : auth.name.trim().split(' ').first;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello $name,',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: YouvText.display(context)?.copyWith(
                                fontSize: 28,
                                height: 1.05,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Welcome to your dashboard 👋',
                              style: YouvText.meta(context)?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.subText,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: _SearchBar(onTap: widget.onNavigateToShop),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _QuickActions(
                      onProducts: widget.onNavigateToShop,
                      onAppointments: widget.onNavigateToAppointments ??
                          () => _book(context),
                      onVideo: widget.onNavigateToVideo,
                      onSkinAnalysis: () => _openSkinAnalysis(context),
                      onOffers: _scrollToOffers,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _HeroBannerSection(
                    banners: _banners,
                    loading: _bannersLoading,
                  ),
                ),
                if (_upcomingAppointments.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: _UpcomingAppointmentsSection(
                        appointments: _upcomingAppointments,
                        onSeeAll: widget.onNavigateToAppointments ??
                            () => _book(context),
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: _RecentOrdersSection(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: _SectionHeader(
                      title: 'Trending products',
                      action: 'Shop',
                      onAction: widget.onNavigateToShop,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: _TrendingProductsRow(),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    key: _offerKey,
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
                    child: _DashboardOffersSection(
                      offers: _dashboardOffers,
                      loading: _offersLoading,
                      onTapOffer: _showOfferDetails,
                      onSeeAll: _scrollToOffers,
                    ),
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

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipOval(
          child: Image.asset(
            'assets/images/youvai_logo.png',
            width: 36,
            height: 36,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.tint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: AppColors.primaryDeep,
                size: 20,
              ),
            ),
          ),
        ),
        const Spacer(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationsPage(),
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.primaryDeep,
              ),
            ),
          ],
        ),
        const CartIconButton(
          backgroundColor: Colors.transparent,
          iconColor: AppColors.primaryDeep,
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                color: AppColors.subText.withValues(alpha: 0.8),
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search products, services...',
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 13,
                    color: AppColors.subText.withValues(alpha: 0.75),
                  ),
                ),
              ),
              Icon(
                Icons.qr_code_scanner_rounded,
                color: AppColors.subText.withValues(alpha: 0.7),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    this.onProducts,
    this.onAppointments,
    this.onVideo,
    this.onSkinAnalysis,
    this.onOffers,
  });

  final VoidCallback? onProducts;
  final VoidCallback? onAppointments;
  final VoidCallback? onVideo;
  final VoidCallback? onSkinAnalysis;
  final VoidCallback? onOffers;

  @override
  Widget build(BuildContext context) {
    final items = [
      _QuickItem(
        label: 'Products',
        icon: Icons.shopping_bag_outlined,
        onTap: onProducts,
      ),
      _QuickItem(
        label: 'Appointment',
        icon: Icons.calendar_today_outlined,
        onTap: onAppointments,
      ),
      _QuickItem(
        label: 'Video',
        icon: Icons.videocam_outlined,
        onTap: onVideo,
      ),
      _QuickItem(
        label: 'Offers',
        icon: Icons.local_offer_outlined,
        onTap: onOffers,
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(child: items[i]),
            ],
          ],
        ),
        if (onSkinAnalysis != null) ...[
          const SizedBox(height: 10),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onSkinAnalysis,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_outlined,
                        color: AppColors.primaryDeep,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'AI Skin analysis',
                        style: YouvText.meta(context)?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.subText,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickItem extends StatelessWidget {
  const _QuickItem({
    required this.label,
    required this.icon,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppColors.primaryDeep, size: 22),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: YouvText.meta(context)?.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBannerSection extends StatefulWidget {
  const _HeroBannerSection({
    required this.banners,
    required this.loading,
  });

  final List<BannerModel> banners;
  final bool loading;

  @override
  State<_HeroBannerSection> createState() => _HeroBannerSectionState();
}

class _HeroBannerSectionState extends State<_HeroBannerSection> {
  int _page = 0;

  Future<void> _openBanner(BuildContext context, BannerModel banner) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BannerDetailsPage(banner: banner),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Container(
          height: 168,
          decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
        ),
      );
    }

    if (widget.banners.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
                final imageUrl = normalizeNetworkImageUrl(banner.imageUrl);
                return GestureDetector(
                  onTap: () => _openBanner(context, banner),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imageUrl.isNotEmpty)
                          Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: AppColors.tint,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image_outlined,
                                color: AppColors.subText,
                              ),
                            ),
                          )
                        else
                          Container(color: AppColors.tint),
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
                                    Colors.black.withValues(alpha: 0.5),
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
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: YouvText.meta(context)?.copyWith(
                                        color: Colors.white
                                            .withValues(alpha: 0.85),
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
                  duration: const Duration(milliseconds: 200),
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: YouvText.subtitle(context)?.copyWith(
              fontSize: 17,
              color: AppColors.primaryDeep,
            ),
          ),
        ),
        GestureDetector(
          onTap: onAction,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Text(
              action,
              style: YouvText.meta(context)?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDeep,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UpcomingAppointmentsSection extends StatelessWidget {
  const _UpcomingAppointmentsSection({
    required this.appointments,
    required this.onSeeAll,
  });

  final List<UpcomingAppointmentModel> appointments;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Upcoming appointments',
          action: 'View all',
          onAction: onSeeAll,
        ),
        const SizedBox(height: 12),
        ...appointments.take(3).map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _UpcomingAppointmentCard(
                  appointment: item,
                  onTap: onSeeAll,
                ),
              ),
            ),
      ],
    );
  }
}

class _UpcomingAppointmentCard extends StatelessWidget {
  const _UpcomingAppointmentCard({
    required this.appointment,
    required this.onTap,
  });

  final UpcomingAppointmentModel appointment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final doctorImage = appointment.doctor?.imageUrl ?? '';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.hairline),
            boxShadow: context.youv.shadowSoft,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 52,
                  height: 52,
                  color: AppColors.tint,
                  child: doctorImage.isNotEmpty
                      ? Image.network(
                          doctorImage,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.person_rounded,
                            color: AppColors.primaryDeep,
                          ),
                        )
                      : const Icon(
                          Icons.person_rounded,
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
                      appointment.doctorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: YouvText.meta(context)?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      appointment.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: YouvText.meta(context)?.copyWith(
                        fontSize: 12,
                        color: AppColors.subText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: AppColors.subText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          appointment.formattedDate,
                          style: YouvText.meta(context)?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: AppColors.subText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          appointment.formattedTime,
                          style: YouvText.meta(context)?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.tint,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      appointment.statusLabel,
                      style: YouvText.meta(context)?.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
                  if (appointment.cost > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '₹${appointment.cost.toStringAsFixed(0)}',
                      style: YouvText.meta(context)?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentOrdersSection extends StatelessWidget {
  const _RecentOrdersSection();

  Future<void> _openOrder(BuildContext context, OrderModel order) async {
    final id = order.detailId;
    if (id <= 0) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderDetailsPage(orderId: id, preview: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.watch<AuthCubit>().state.isLoggedIn;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Recent orders',
          action: 'View all',
          onAction: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const TransactionHistoryPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        if (!loggedIn)
          const _EmptyRecentOrdersCard(
            title: 'Track your orders',
            subtitle: 'Sign in to see incomplete orders here.',
          )
        else
          BlocBuilder<OrderCubit, OrderState>(
            builder: (context, state) {
              final recent = state.recentOrders.take(5).toList(growable: false);
              if (state.recentLoading && recent.isEmpty) {
                return Column(
                  children: List.generate(
                    1,
                    (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        height: 130,
                        decoration: YouvSurfaces.inset(radius: YouvRadii.l),
                      ),
                    ),
                  ),
                );
              }
              if (state.recentError != null && recent.isEmpty) {
                return _EmptyRecentOrdersCard(
                  title: 'Couldn’t load orders',
                  subtitle: 'Pull to refresh and try again.',
                );
              }
              if (recent.isEmpty) {
                return const _EmptyRecentOrdersCard(
                  title: 'No active orders',
                  subtitle: 'Incomplete orders will show up here.',
                );
              }
              return Column(
                children: recent
                    .map(
                      (order) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _RecentOrderCard(
                          order: order,
                          onTap: () => _openOrder(context, order),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
      ],
    );
  }
}

class _EmptyRecentOrdersCard extends StatelessWidget {
  const _EmptyRecentOrdersCard({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.hairline),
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
              Icons.receipt_long_outlined,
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
                  title,
                  style: YouvText.meta(context)?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrderCard extends StatelessWidget {
  const _RecentOrderCard({required this.order, required this.onTap});

  final OrderModel order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shippingStatus = order.shippingStatus.trim().isNotEmpty
        ? order.shippingStatusLabel
        : order.statusLabel;
    final shippingAddress = order.shippingAddressDisplay;
    final itemCount = order.itemCount > 0
        ? order.itemCount
        : order.items.fold<int>(0, (s, p) => s + p.quantity);
    final thumbs = order.items
        .map((e) => normalizeNetworkImageUrl(e.imageUrl))
        .where((u) => u.isNotEmpty)
        .take(3)
        .toList();
    final extra = (order.items.length - thumbs.length).clamp(0, 99);
    final payment = order.paymentModeLabel;
    final isCod = payment.toLowerCase().contains('cod') ||
        payment.toLowerCase().contains('cash');
    final firstItemName =
        order.items.isNotEmpty ? order.items.first.productName.trim() : '';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.hairline),
            boxShadow: context.youv.shadowSoft,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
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
                        Text(
                          [
                            if (order.formattedDate.isNotEmpty)
                              order.formattedDate,
                            if (itemCount > 0)
                              '$itemCount item${itemCount == 1 ? '' : 's'}',
                          ].join(' • '),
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
                      color: AppColors.tint,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      shippingStatus,
                      style: YouvText.meta(context)?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (shippingAddress.isNotEmpty)
                          Text(
                            'Shipping to ${shippingAddress.split('\n').first}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: YouvText.meta(context)?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else if (firstItemName.isNotEmpty)
                          Text(
                            firstItemName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: YouvText.meta(context)?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Text(
                          [
                            if (payment.isNotEmpty && payment != 'Not available')
                              payment,
                            if (order.paymentStatusLabel.isNotEmpty)
                              order.paymentStatusLabel,
                          ].join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: YouvText.meta(context)?.copyWith(
                            fontSize: 11,
                            color: AppColors.subText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (thumbs.isNotEmpty)
                    Row(
                      children: [
                        for (var i = 0; i < thumbs.length; i++)
                          Container(
                            margin: EdgeInsets.only(left: i == 0 ? 0 : 4),
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: Colors.white, width: 1.5),
                              color: AppColors.tint,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              thumbs[i],
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.spa_outlined,
                                size: 14,
                                color: AppColors.primary.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        if (extra > 0)
                          Container(
                            margin: const EdgeInsets.only(left: 4),
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.tint,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '+$extra',
                              style: YouvText.meta(context)?.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '₹ ${order.total.toStringAsFixed(0)}',
                    style: YouvText.meta(context)?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  if (isCod) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'COD',
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    'Track order',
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
      ),
    );
  }
}

class _TrendingProductsRow extends StatelessWidget {
  const _TrendingProductsRow();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state.status == ProductStatus.loading ||
            state.status == ProductStatus.initial) {
          return SizedBox(
            height: 190,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              scrollDirection: Axis.horizontal,
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, _) => Container(
                width: 130,
                decoration: YouvSurfaces.inset(radius: 16),
              ),
            ),
          );
        }

        final items = state.allProducts.take(8).toList(growable: false);
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: YouvSurfaces.card(radius: YouvRadii.l),
              child: Text('No products yet.', style: YouvText.meta(context)),
            ),
          );
        }

        return SizedBox(
          height: 200,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final p = items[i];
              return _TrendingCard(
                title: p.shortTitle,
                price: p.price,
                showPrice: p.showPrice,
                imageUrl: p.image,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsPage(product: p),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TrendingCard extends StatelessWidget {
  const _TrendingCard({
    required this.title,
    required this.price,
    required this.showPrice,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final double price;
  final bool showPrice;
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 130,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: () {
                    final url = normalizeNetworkImageUrl(imageUrl);
                    if (url.isEmpty) {
                      return Icon(
                        Icons.spa_outlined,
                        color: AppColors.primary.withValues(alpha: 0.5),
                      );
                    }
                    return Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.spa_outlined,
                        color: AppColors.primary.withValues(alpha: 0.5),
                      ),
                    );
                  }(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: YouvText.meta(context)?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  color: AppColors.primaryDeep,
                ),
              ),
              if (showPrice) ...[
                const SizedBox(height: 4),
                Text(
                  '₹ ${price.toStringAsFixed(0)}',
                  style: YouvText.meta(context)?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDeep,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardOffersSection extends StatelessWidget {
  const _DashboardOffersSection({
    required this.offers,
    required this.loading,
    required this.onTapOffer,
    required this.onSeeAll,
  });

  final List<OfferModel> offers;
  final bool loading;
  final ValueChanged<OfferModel> onTapOffer;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (offers.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: 'Special offers',
          action: 'See all',
          onAction: onSeeAll,
        ),
        const SizedBox(height: 12),
        ...offers.map(
          (offer) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _DashboardOfferCard(
              offer: offer,
              onTap: () => onTapOffer(offer),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardOfferCard extends StatelessWidget {
  const _DashboardOfferCard({required this.offer, required this.onTap});

  final OfferModel offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final productName = offer.product?.name.trim() ?? '';
    final productCategory =
        (offer.product?.category.trim().isNotEmpty == true
                ? offer.product!.category
                : offer.category)
            .trim();
    final subtitle = [
      if (offer.discountLabel.isNotEmpty) offer.discountLabel,
      if (productName.isNotEmpty) productName,
      if (productCategory.isNotEmpty && productName.isEmpty) productCategory,
    ].join(' · ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 120,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFFF5C4C8), Color(0xFFFDE7E9), Color(0xFFFFF5F6)],
            ),
            border: Border.all(color: AppColors.hairline.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer.title.isNotEmpty ? offer.title : 'Special offer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: YouvText.subtitle(context)?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 12,
                          color: AppColors.subText,
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (offer.couponCode.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primaryDeep.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          'Use code: ${offer.couponCode}',
                          style: YouvText.meta(context)?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDeep,
                          ),
                        ),
                      )
                    else if (offer.offerType.isNotEmpty)
                      Text(
                        offer.offerType.replaceAll('_', ' '),
                        style: YouvText.meta(context)?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDeep,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 78,
                  height: 88,
                  child: offer.imageUrl.isNotEmpty
                      ? Image.network(
                          offer.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: AppColors.tint,
                            child: Icon(
                              Icons.local_offer_outlined,
                              color: AppColors.primary.withValues(alpha: 0.5),
                            ),
                          ),
                        )
                      : ColoredBox(
                          color: AppColors.tint,
                          child: Icon(
                            Icons.spa_rounded,
                            size: 36,
                            color: AppColors.primary.withValues(alpha: 0.35),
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

class _DashboardOfferDetailsSheet extends StatelessWidget {
  const _DashboardOfferDetailsSheet({required this.offer});

  final OfferModel offer;

  @override
  Widget build(BuildContext context) {
    final product = offer.product;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.hairline,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (offer.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1.9,
                  child: Image.network(
                    offer.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) =>
                        Container(color: AppColors.tint),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              offer.title.isNotEmpty ? offer.title : 'Special offer',
              style: YouvText.subtitle(context)?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDeep,
              ),
            ),
            if (offer.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                offer.description,
                style: YouvText.body(context)?.copyWith(height: 1.5),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (offer.discountLabel.isNotEmpty)
                  _OfferMetaPill(label: offer.discountLabel),
                if (offer.couponCode.isNotEmpty)
                  _OfferMetaPill(label: 'Code: ${offer.couponCode}'),
                if (offer.offerType.isNotEmpty)
                  _OfferMetaPill(
                    label: offer.offerType.replaceAll('_', ' '),
                  ),
                if (offer.minOrderAmount > 0)
                  _OfferMetaPill(
                    label:
                        'Min order ₹${offer.minOrderAmount.toStringAsFixed(0)}',
                  ),
              ],
            ),
            if (offer.validityLabel.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                offer.validityLabel,
                style:
                    YouvText.meta(context)?.copyWith(color: AppColors.subText),
              ),
            ],
            if (product != null) ...[
              const SizedBox(height: 18),
              Text(
                'About this offer',
                style: YouvText.meta(context)?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: YouvSurfaces.card(radius: YouvRadii.l),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: product.imageUrl.isNotEmpty
                          ? Image.network(
                              product.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.spa_outlined),
                            )
                          : const Icon(Icons.spa_outlined),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name.isNotEmpty
                                ? product.name
                                : 'Featured product',
                            style: YouvText.meta(context)?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                          if (product.category.isNotEmpty)
                            Text(
                              product.category,
                              style: YouvText.meta(context)?.copyWith(
                                color: AppColors.subText,
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OfferMetaPill extends StatelessWidget {
  const _OfferMetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: YouvText.meta(context)?.copyWith(
          color: AppColors.primaryDeep,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// Kept for any existing navigation references.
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
              const Spacer(),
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
                      child: const Icon(
                        Icons.circle,
                        color: AppColors.primaryDeep,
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
