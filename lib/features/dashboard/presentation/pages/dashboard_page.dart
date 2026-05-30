import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/auth_gate.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../shop/data/models/product_model.dart';
import 'book_appointment_page.dart';
import 'services_page.dart';

// ─── Entry point ─────────────────────────────────────────────────────────────

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, this.onNavigateToShop});
  final VoidCallback? onNavigateToShop;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _fade;
  late final Animation<double> _pulse;

  static const _aiScore = 87;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fade,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Hero greeting ──
            SliverToBoxAdapter(
              child: _HeroSection(pulse: _pulse),
            ),

            // ── AI Skin Score ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _AISkinScoreCard(score: _aiScore, pulse: _pulse),
              ),
            ),

            // ── AI Insights ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: _AIInsightsRow(),
              ),
            ),

            // ── Quick Actions ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: _QuickActions(
                  onBook: () async {
                    final ok = await ensureAuthenticated(context);
                    if (!ok || !context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BookAppointmentPage(),
                      ),
                    );
                  },
                  onShop: widget.onNavigateToShop,
                  onServices: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ServicesPage()),
                  ),
                ),
              ),
            ),

            // ── Recommended Products ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 28),
                child: _RecommendedSection(onViewAll: widget.onNavigateToShop),
              ),
            ),

            // ── Real Results ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                child: _RealResultsCard(),
              ),
            ),

            // ── Appointment CTA ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: _AppointmentBanner(
                  onBook: () async {
                    final ok = await ensureAuthenticated(context);
                    if (!ok || !context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const BookAppointmentPage(),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
      ),
    );
  }
}

// ─── Hero Section ─────────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.pulse});
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.heroBgGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          // Subtle decorative circles
          AnimatedBuilder(
            animation: pulse,
            builder: (_, _) => Positioned(
              top: -40 + pulse.value * 6,
              right: -60,
              child: Opacity(
                opacity: 0.06 + pulse.value * 0.03,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.aiGold,
                  ),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: pulse,
            builder: (_, _) => Positioned(
              bottom: 20,
              left: -30,
              child: Opacity(
                opacity: 0.05 + pulse.value * 0.02,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        'assets/images/youvai_logo.png',
                        height: 28,
                        fit: BoxFit.contain,
                      ),
                      _GlassPill(
                        icon: Icons.star_rounded,
                        iconColor: AppColors.aiGold,
                        text: '1,240 pts',
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Greeting
                  Text(
                    'Good Morning',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Radiant Skin,\n',
                          style: GoogleFonts.poppins(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.1,
                            letterSpacing: -1.0,
                          ),
                        ),
                        TextSpan(
                          text: 'Powered by AI',
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: AppColors.aiGold,
                            fontStyle: FontStyle.italic,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Dermatologist-backed treatments &\nAI-driven personalised skincare.',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.65),
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.icon,
    required this.iconColor,
    required this.text,
  });
  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── AI Skin Score Card ───────────────────────────────────────────────────────

class _AISkinScoreCard extends StatelessWidget {
  const _AISkinScoreCard({required this.score, required this.pulse});
  final int score;
  final Animation<double> pulse;

  static const _metrics = [
    _MetricItem('Hydration',   0.78, Color(0xFF4A90D9)),
    _MetricItem('Glow',        0.82, AppColors.aiGold),
    _MetricItem('Symmetry',    0.91, AppColors.success),
    _MetricItem('Aging Score', 0.73, Color(0xFF9B7FD4)),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.10),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome, size: 12, color: Colors.white),
                    const SizedBox(width: 5),
                    Text(
                      'AI ANALYSIS',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(Icons.trending_up_rounded,
                      size: 14, color: AppColors.success),
                  const SizedBox(width: 4),
                  Text(
                    '+2 this week',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Score + metrics row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular arc gauge
              _SkinScoreArc(score: score, pulse: pulse),
              const SizedBox(width: 24),
              // Metric bars
              Expanded(
                child: Column(
                  children: _metrics
                      .map((m) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _MetricRow(item: m),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // CTA
          GestureDetector(
            onTap: () {},
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.biotech_outlined,
                      color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Analyze My Skin Now',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkinScoreArc extends StatelessWidget {
  const _SkinScoreArc({required this.score, required this.pulse});
  final int score;
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulse,
      builder: (_, _) => SizedBox(
        width: 118,
        height: 118,
        child: CustomPaint(
          painter: _ArcPainter(score: score, glowIntensity: pulse.value),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$score',
                  style: GoogleFonts.poppins(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                    height: 1.0,
                    letterSpacing: -1,
                  ),
                ),
                Text(
                  'SCORE',
                  style: GoogleFonts.poppins(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: AppColors.subText,
                    letterSpacing: 2.0,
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

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.score, required this.glowIntensity});
  final int score;
  final double glowIntensity;

  static const _startAngle = math.pi * 0.65;
  static const _totalSweep = math.pi * 1.7;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.46;
    const strokeWidth = 9.0;

    // Track
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _startAngle,
      _totalSweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = AppColors.border,
    );

    final scoreRect = Rect.fromCircle(center: center, radius: radius);
    final sweepAngle = (score / 100) * _totalSweep;

    // Glow halo
    if (glowIntensity > 0) {
      canvas.drawArc(
        scoreRect,
        _startAngle,
        sweepAngle,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth + 5
          ..strokeCap = StrokeCap.round
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 * glowIntensity)
          ..color = AppColors.aiGold.withValues(alpha: 0.35 * glowIntensity),
      );
    }

    // Score arc — gold to espresso gradient
    canvas.drawArc(
      scoreRect,
      _startAngle,
      sweepAngle,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [Color(0xFFE8CB8A), Color(0xFF6A4E42)],
        ).createShader(scoreRect),
    );
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) =>
      old.score != score || old.glowIntensity != glowIntensity;
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.item});
  final _MetricItem item;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              item.label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.subText,
              ),
            ),
            const Spacer(),
            Text(
              '${(item.value * 100).round()}%',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: item.value,
            minHeight: 5,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(item.color),
          ),
        ),
      ],
    );
  }
}

class _MetricItem {
  const _MetricItem(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

// ─── AI Insights Row ──────────────────────────────────────────────────────────

class _AIInsightsRow extends StatelessWidget {
  static const _insights = [
    _InsightData(
      icon: Icons.water_drop_outlined,
      text: 'Hydration improved 8%',
      color: Color(0xFF4A90D9),
    ),
    _InsightData(
      icon: Icons.wb_sunny_outlined,
      text: 'Glow up 12% since last scan',
      color: AppColors.aiGold,
    ),
    _InsightData(
      icon: Icons.shield_outlined,
      text: 'Skin barrier strengthening',
      color: AppColors.success,
    ),
    _InsightData(
      icon: Icons.nights_stay_outlined,
      text: 'Dark circles reduced 5%',
      color: Color(0xFF9B7FD4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Your AI Insights',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _insights.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _InsightChip(data: _insights[i]),
          ),
        ),
      ],
    );
  }
}

class _InsightChip extends StatelessWidget {
  const _InsightChip({required this.data});
  final _InsightData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: data.color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: data.color.withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, size: 17, color: data.color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              data.text,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightData {
  const _InsightData({
    required this.icon,
    required this.text,
    required this.color,
  });
  final IconData icon;
  final String text;
  final Color color;
}

// ─── Quick Actions ────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onBook,
    required this.onShop,
    required this.onServices,
  });
  final VoidCallback onBook;
  final VoidCallback? onShop;
  final VoidCallback onServices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _ActionTile(
              icon: Icons.biotech_outlined,
              label: 'Analyze\nSkin',
              gradient: AppColors.goldGradient,
              onTap: () {},
            ),
            const SizedBox(width: 12),
            _ActionTile(
              icon: Icons.calendar_today_rounded,
              label: 'Book\nAppointment',
              gradient: AppColors.brandGradient,
              onTap: onBook,
            ),
            const SizedBox(width: 12),
            _ActionTile(
              icon: Icons.storefront_outlined,
              label: 'Shop\nProducts',
              gradient: const LinearGradient(
                colors: [Color(0xFF5A8A6A), Color(0xFF3A7D44)],
              ),
              onTap: onShop ?? () {},
            ),
            const SizedBox(width: 12),
            _ActionTile(
              icon: Icons.auto_graph_rounded,
              label: 'View\nProgress',
              gradient: const LinearGradient(
                colors: [Color(0xFF7B6ED4), Color(0xFF5B4AB0)],
              ),
              onTap: onServices,
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: gradient.colors.last.withValues(alpha: 0.28),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Recommended Products ─────────────────────────────────────────────────────

class _RecommendedSection extends StatelessWidget {
  const _RecommendedSection({this.onViewAll});
  final VoidCallback? onViewAll;

  static const _products = [
    _ProductData(
      id: 1001,
      name: 'Daily Barrier\nCleanser',
      concern: 'Dry & sensitive',
      price: '₹699',
      numericPrice: 699,
      tag: 'Best Seller',
      matchScore: 96,
    ),
    _ProductData(
      id: 1002,
      name: 'Acne Control\nSerum',
      concern: 'Acne-prone skin',
      price: '₹1,199',
      numericPrice: 1199,
      tag: 'AI Pick',
      matchScore: 94,
    ),
    _ProductData(
      id: 1003,
      name: 'Pigment Correct\nSPF 50',
      concern: 'Pigmentation',
      price: '₹899',
      numericPrice: 899,
      tag: null,
      matchScore: 88,
    ),
    _ProductData(
      id: 1004,
      name: 'Deep Hydra\nSerum',
      concern: 'All skin types',
      price: '₹1,499',
      numericPrice: 1499,
      tag: 'New',
      matchScore: 91,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeader(
            title: 'Recommended For You',
            subtitle: 'Curated by AI based on your skin profile',
            onViewAll: onViewAll,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 242,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) => _ProductCard(product: _products[i]),
          ),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final _ProductData product;

  ProductModel get _cartProduct => ProductModel(
        id: product.id,
        title: product.name.replaceAll('\n', ' '),
        description: product.concern,
        category: 'Skincare',
        image: 'assets/images/youvai_logo.png',
        price: product.numericPrice,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image area
          Container(
            height: 112,
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.spa_outlined,
                    size: 38,
                    color: AppColors.aiGold,
                  ),
                ),
                if (product.tag != null)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: product.tag == 'AI Pick'
                            ? AppColors.goldGradient
                            : AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.tag!,
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                // AI match score badge
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Text(
                      '${product.matchScore}% match',
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                      fontSize: 12.5,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.concern,
                    maxLines: 1,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.subText,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        product.price,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      BlocBuilder<CartCubit, CartState>(
                        builder: (context, cartState) {
                          final match = cartState.items
                              .where((it) => it.product.id == product.id);
                          final qty =
                              match.isNotEmpty ? match.first.quantity : 0;

                          if (qty > 0) {
                            return _MiniStepper(
                              qty: qty,
                              onDec: () => context
                                  .read<CartCubit>()
                                  .updateQuantity(product.id, qty - 1),
                              onInc: () => context
                                  .read<CartCubit>()
                                  .addProduct(_cartProduct),
                            );
                          }

                          return GestureDetector(
                            onTap: () {
                              context.read<CartCubit>().addProduct(_cartProduct);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(SnackBar(
                                  content: Text(
                                    '${product.name.replaceAll('\n', ' ')} added',
                                  ),
                                  duration: const Duration(seconds: 1),
                                ));
                            },
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandGradient,
                                borderRadius: BorderRadius.circular(9),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.25),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStepper extends StatelessWidget {
  const _MiniStepper(
      {required this.qty, required this.onDec, required this.onInc});
  final int qty;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SBtn(
            icon: qty == 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onTap: onDec,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              '$qty',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          _SBtn(icon: Icons.add_rounded, onTap: onInc),
        ],
      ),
    );
  }
}

class _SBtn extends StatelessWidget {
  const _SBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: SizedBox(
        width: 26,
        height: 28,
        child: Icon(icon, size: 13, color: AppColors.primary),
      ),
    );
  }
}

// ─── Real Results Card ────────────────────────────────────────────────────────

class _RealResultsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Real Results',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '8 weeks',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 4),
            child: Text(
              'Acne Reduction Treatment',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.subText,
              ),
            ),
          ),
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(24)),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _ResultPanel(
                      tag: 'BEFORE',
                      accentColor: AppColors.subText,
                      bgColor: const Color(0xFFF2ECEC),
                      desc: 'Severe breakout',
                      imagePath: 'assets/images/Before.png',
                    ),
                  ),
                  Container(width: 1, color: AppColors.border),
                  Expanded(
                    child: _ResultPanel(
                      tag: 'AFTER',
                      accentColor: AppColors.primary,
                      bgColor: AppColors.surfaceTint,
                      desc: 'Clear, even skin',
                      imagePath: 'assets/images/After.png',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.tag,
    required this.accentColor,
    required this.bgColor,
    required this.desc,
    required this.imagePath,
  });
  final String tag;
  final Color accentColor;
  final Color bgColor;
  final String desc;
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      color: bgColor,
      child: Column(
        children: [
          Expanded(
            child: Image.asset(
              imagePath,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: Icon(Icons.image_outlined,
                    size: 32, color: AppColors.subText),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: TextStyle(fontSize: 11, color: AppColors.subText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Appointment Banner ───────────────────────────────────────────────────────

class _AppointmentBanner extends StatelessWidget {
  const _AppointmentBanner({required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onBook,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AppColors.heroBgGradient,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkMaroon.withValues(alpha: 0.30),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -8,
              top: -20,
              child: Opacity(
                opacity: 0.08,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.aiGold,
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.aiGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.aiGold.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'BOOK A CONSULTATION',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.aiGold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Ready to\nGlow?',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Get a personalised skin plan\nfrom our dermatologists.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.7),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Book Appointment',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.aiGold.withValues(alpha: 0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.calendar_month_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.subtitle,
    this.onViewAll,
  });
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  letterSpacing: -0.3,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.subText,
                  ),
                ),
            ],
          ),
        ),
        if (onViewAll != null)
          GestureDetector(
            onTap: onViewAll,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceTint,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Data models ──────────────────────────────────────────────────────────────

class _ProductData {
  const _ProductData({
    required this.id,
    required this.name,
    required this.concern,
    required this.price,
    required this.numericPrice,
    required this.matchScore,
    this.tag,
  });
  final int id;
  final String name;
  final String concern;
  final String price;
  final double numericPrice;
  final int matchScore;
  final String? tag;
}
