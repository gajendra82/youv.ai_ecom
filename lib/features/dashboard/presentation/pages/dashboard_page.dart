import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../shop/data/models/product_model.dart';
import '../../../shop/presentation/bloc/product_bloc.dart';
import '../../../shop/presentation/pages/product_details_page.dart';
import 'book_appointment_page.dart';
import '../../skin_analysis_webview_page.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class DashboardPage extends StatefulWidget {  // data or state which changes over time are written inside the stateful widget
  const DashboardPage({
    super.key,
    this.onNavigateToShop,
    this.onNavigateToAppointments,
  });
  final VoidCallback? onNavigateToShop;
  final VoidCallback? onNavigateToAppointments;

  @override
  State<DashboardPage> createState() => _DashboardPageState();  // this is the home page of the app 
  // which is the dashboard page and it contains the quick actions, banner, trending products, etc.
}

class _DashboardPageState extends State<DashboardPage> {
  Future<void> _book(BuildContext context) async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: _QuickActions(
                  onProducts: widget.onNavigateToShop,
                  onAppointments: widget.onNavigateToAppointments ?? () => _book(context),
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
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: _BannerPlaceholder(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: _OurServicesSection(onBook: () => _book(context)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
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
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: BlocBuilder<ProductBloc, ProductState>(
                    builder: (context, state) {
                      if (state.status == ProductStatus.initial) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!context.mounted) return;
                          context
                              .read<ProductBloc>()
                              .add(const ProductsRequested());
                        });
                        return const _TrendingSkeleton();
                      }
                      if (state.status == ProductStatus.loading) {
                        return const _TrendingSkeleton();
                      }
                      if (state.status == ProductStatus.failure) {
                        return Container(
                          decoration: YouvSurfaces.card(radius: YouvRadii.l),
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            state.errorMessage ?? 'Couldn’t load products.',
                            style: YouvText.meta(context),
                          ),
                        );
                      }

                      final items = state.allProducts
                          .take(2)
                          .toList(growable: false);
                      if (items.isEmpty) {
                        return Container(
                          decoration: YouvSurfaces.card(radius: YouvRadii.l),
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'No products yet.',
                            style: YouvText.meta(context),
                          ),
                        );
                      }

                      return ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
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
              ),
            ],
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

class _BannerPlaceholder extends StatelessWidget {
  const _BannerPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 178,
      width: double.infinity,
      decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
      child: Center(
        child: Text(
          'Promotional banners',
          style: YouvText.meta(context)?.copyWith(
            color: AppColors.subText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _OurServicesSection extends StatefulWidget {
  const _OurServicesSection({required this.onBook});

  final VoidCallback onBook;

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
                  Text(
                    '$total',
                    style: YouvText.meta(context)?.copyWith(
                      color: AppColors.subText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (state.status == ProductStatus.loading ||
                state.status == ProductStatus.initial)
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 3,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, __) => Container(
                    width: 140,
                    decoration: YouvSurfaces.inset(radius: YouvRadii.m),
                  ),
                ),
              )
            else if (total == 0)
              Container(
                height: 72,
                alignment: Alignment.center,
                decoration: YouvSurfaces.inset(radius: YouvRadii.m),
                child: Text(
                  'No services available.',
                  style: YouvText.meta(context)?.copyWith(
                    color: AppColors.subText,
                  ),
                ),
              )
            else
              SizedBox(
                height: 100,
                child: ListView.separated(
                  controller: _scrollCtrl,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: services.length +
                      (state.isLoadingMoreServices ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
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
                      onTap: widget.onBook,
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
        width: 140,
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
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.spa_outlined,
                          size: 18,
                          color: AppColors.text,
                        ),
                      ),
              ),
            ),
            const Spacer(),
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
