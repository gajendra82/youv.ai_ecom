import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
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
  // ── Hero entrance ──
  late final AnimationController _heroCtrl;
  late final Animation<double> _heroFade;
  late final Animation<Offset> _heroSlide;
  late final Animation<double> _heroBadgeFade;
  late final Animation<Offset> _heroBadgeSlide;

  // ── Sections stagger ──
  late final AnimationController _sectionsCtrl;
  late final List<Animation<double>> _sectionFades;
  late final List<Animation<Offset>> _sectionSlides;

  // ── Floating orb pulse ──
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  static const int _sectionCount = 6;

  @override
  void initState() {
    super.initState();

    _heroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _heroFade = CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOut);
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _heroCtrl, curve: Curves.easeOutCubic));
    _heroBadgeFade = CurvedAnimation(
      parent: _heroCtrl,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );
    _heroBadgeSlide = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _heroCtrl,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
    ));

    _sectionsCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _sectionFades = List.generate(_sectionCount, (i) {
      final start = (i * 0.12).clamp(0.0, 0.85);
      final end = (start + 0.25).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _sectionsCtrl,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _sectionSlides = List.generate(_sectionCount, (i) {
      final start = (i * 0.12).clamp(0.0, 0.85);
      final end = (start + 0.3).clamp(0.0, 1.0);
      return Tween<Offset>(
        begin: const Offset(0, 0.14),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _sectionsCtrl,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      ));
    });

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _heroCtrl.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _sectionsCtrl.forward();
    });
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    _sectionsCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  Widget _section(int index, Widget child) {
    return FadeTransition(
      opacity: _sectionFades[index],
      child: SlideTransition(position: _sectionSlides[index], child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Animated hero ──
          SliverToBoxAdapter(
            child: _AnimatedHero(
              heroFade: _heroFade,
              heroSlide: _heroSlide,
              badgeFade: _heroBadgeFade,
              badgeSlide: _heroBadgeSlide,
              pulse: _pulse,
              onBookAppointment: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
              ),
              onShop: widget.onNavigateToShop,
            ),
          ),

          // ── Search bar ──
          SliverToBoxAdapter(
            child: _section(
              0,
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: _SearchBar(onTap: widget.onNavigateToShop),
              ),
            ),
          ),

          // ── Stats strip ──
          SliverToBoxAdapter(
            child: _section(
              1,
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: _StatsStrip(),
              ),
            ),
          ),

          // ── Services showcase ──
          SliverToBoxAdapter(
            child: _section(
              2,
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: _ServicesShowcase(
                  onViewAll: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ServicesPage()),
                  ),
                  onBook: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
                  ),
                ),
              ),
            ),
          ),

          // ── Featured products ──
          SliverToBoxAdapter(
            child: _section(
              3,
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: _FeaturedProductsSection(
                  onViewAll: widget.onNavigateToShop,
                ),
              ),
            ),
          ),

          // ── Skin concerns ──
          SliverToBoxAdapter(
            child: _section(
              4,
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 30, 20, 0),
                child: _SkinConcernsSection(),
              ),
            ),
          ),

          // ── Before / After + CTA ──
          SliverToBoxAdapter(
            child: _section(
              5,
              Padding(
                padding: const EdgeInsets.only(top: 30),
                child: _BeforeAfterSection(
                  onBook: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 64)),
        ],
      ),
    );
  }
}

// ─── Animated Hero ────────────────────────────────────────────────────────────

class _AnimatedHero extends StatelessWidget {
  const _AnimatedHero({
    required this.heroFade,
    required this.heroSlide,
    required this.badgeFade,
    required this.badgeSlide,
    required this.pulse,
    required this.onBookAppointment,
    required this.onShop,
  });

  final Animation<double> heroFade;
  final Animation<Offset> heroSlide;
  final Animation<double> badgeFade;
  final Animation<Offset> badgeSlide;
  final Animation<double> pulse;
  final VoidCallback onBookAppointment;
  final VoidCallback? onShop;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 420,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ── Decorative orbs ──
          AnimatedBuilder(
            animation: pulse,
            builder: (_, child) => Positioned(
              top: -30 + pulse.value * 8,
              right: -50 + pulse.value * 6,
              child: Opacity(
                opacity: 0.12 + pulse.value * 0.06,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: pulse,
            builder: (_, child) => Positioned(
              bottom: 40 - pulse.value * 6,
              right: 20 + pulse.value * 4,
              child: Opacity(
                opacity: 0.07 + pulse.value * 0.04,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: pulse,
            builder: (_, child) => Positioned(
              bottom: 60,
              left: -30 + pulse.value * 5,
              child: Opacity(
                opacity: 0.06 + pulse.value * 0.04,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),

          // ── Sparkle dots ──
          ..._buildSparkles(),

          // ── Safe area + content ──
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top bar: logo + loyalty badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        FadeTransition(
                          opacity: heroFade,
                          child: Image.asset(
                            'assets/images/youvai_logo.png',
                            height: 30,
                            fit: BoxFit.contain,
                          ),
                        ),
                        SlideTransition(
                          position: badgeSlide,
                          child: FadeTransition(
                            opacity: badgeFade,
                            child: _GlassBadge(
                              icon: Icons.star_rounded,
                              iconColor: const Color(0xFFFFD700),
                              text: '1,240 pts',
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    // Main headline
                    SlideTransition(
                      position: heroSlide,
                      child: FadeTransition(
                        opacity: heroFade,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HeroTag(label: 'AESTHETIC CLINIC & SPA'),
                            const SizedBox(height: 12),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Radiant Skin,\n',
                                    style: GoogleFonts.poppins(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.1,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Redefined',
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.lightMauve,
                                      fontStyle: FontStyle.italic,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Dermatologist-backed treatments &\nclinically tested skincare products.',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                color: Colors.white.withValues(alpha: 0.78),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // CTA buttons
                    FadeTransition(
                      opacity: badgeFade,
                      child: Row(
                        children: [
                          _HeroButton(
                            label: 'Book Now',
                            icon: Icons.calendar_today_rounded,
                            filled: true,
                            onTap: onBookAppointment,
                          ),
                          const SizedBox(width: 12),
                          _HeroButton(
                            label: 'Shop Products',
                            icon: Icons.storefront_outlined,
                            filled: false,
                            onTap: onShop ?? () {},
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom wave ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: _WaveClipper(),
              child: Container(height: 48, color: AppColors.background),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSparkles() {
    final positions = [
      (0.82, 0.22),
      (0.12, 0.45),
      (0.67, 0.58),
      (0.28, 0.18),
      (0.9, 0.6),
    ];
    return positions.asMap().entries.map((e) {
      final i = e.key;
      final (xFrac, yFrac) = e.value;
      return AnimatedBuilder(
        animation: pulse,
        builder: (_, child) {
          final phase = (pulse.value + i * 0.2) % 1.0;
          return Positioned(
            left: xFrac * 380,
            top: yFrac * 400,
            child: Opacity(
              opacity: (math.sin(phase * math.pi) * 0.5).clamp(0.0, 0.5),
              child: const Icon(
                Icons.star_rounded,
                size: 8,
                color: Colors.white,
              ),
            ),
          );
        },
      );
    }).toList();
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          color: filled ? Colors.white : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: filled
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.4)),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: filled ? AppColors.deepBrick : Colors.white,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: filled ? AppColors.deepBrick : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassBadge extends StatelessWidget {
  const _GlassBadge({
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
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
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

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path()
      ..lineTo(0, size.height * 0.3)
      ..quadraticBezierTo(
        size.width * 0.25, size.height * 0.7,
        size.width * 0.5, size.height * 0.5,
      )
      ..quadraticBezierTo(
        size.width * 0.75, size.height * 0.3,
        size.width, size.height * 0.6,
      )
      ..lineTo(size.width, 0)
      ..close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}

// ─── Search Bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepBrick.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search treatments, products…',
                    hintStyle: GoogleFonts.poppins(
                      color: AppColors.subText.withValues(alpha: 0.55),
                      fontSize: 13.5,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 10),
                      child: Icon(
                        Icons.search_rounded,
                        color: AppColors.mediumRose,
                        size: 22,
                      ),
                    ),
                    prefixIconConstraints: const BoxConstraints(minWidth: 0),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(6),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Stats Strip ─────────────────────────────────────────────────────────────

class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    const stats = [
      ('5,000+', 'Patients'),
      ('15+', 'Treatments'),
      ('98%', 'Satisfaction'),
      ('8+', 'Years'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBrick.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: stats.asMap().entries.map((e) {
          final i = e.key;
          final (value, label) = e.value;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppColors.brandGradient.createShader(bounds),
                        child: Text(
                          value,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.subText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < stats.length - 1)
                  Container(
                    width: 1,
                    height: 32,
                    color: AppColors.border,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Services Showcase ────────────────────────────────────────────────────────

class _ServicesShowcase extends StatelessWidget {
  const _ServicesShowcase({required this.onViewAll, required this.onBook});
  final VoidCallback onViewAll;
  final VoidCallback onBook;

  static const _services = [
    _ServiceData(
      title: 'Skin\nTreatments',
      subtitle: '8 services',
      icon: Icons.face_retouching_natural,
      gradient: [Color(0xFF663635), Color(0xFF4A2524)],
      tag: 'Popular',
    ),
    _ServiceData(
      title: 'Anti-\nAgeing',
      subtitle: '5 services',
      icon: Icons.auto_awesome,
      gradient: [Color(0xFFC89FA1), Color(0xFF8C5355)],
      tag: 'Trending',
    ),
    _ServiceData(
      title: 'Hair\nRestoration',
      subtitle: '4 services',
      icon: Icons.content_cut_rounded,
      gradient: [Color(0xFF8C5355), Color(0xFF663635)],
      tag: null,
    ),
    _ServiceData(
      title: 'Body\nContouring',
      subtitle: '3 services',
      icon: Icons.fitness_center_outlined,
      gradient: [Color(0xFF4A2524), Color(0xFF8C5355)],
      tag: 'New',
    ),
  ];

  static const _popularTreatments = [
    _TreatmentData(
      name: 'HydraFacial',
      duration: '40 min',
      price: '₹3,499',
      icon: Icons.water_drop_outlined,
    ),
    _TreatmentData(
      name: 'Botox',
      duration: '20 min',
      price: '₹8,999',
      icon: Icons.auto_fix_high_outlined,
    ),
    _TreatmentData(
      name: 'Chemical Peel',
      duration: '35 min',
      price: '₹2,499',
      icon: Icons.spa_outlined,
    ),
    _TreatmentData(
      name: 'Laser Skin',
      duration: '45 min',
      price: '₹5,999',
      icon: Icons.flash_on_outlined,
    ),
    _TreatmentData(
      name: 'Hair PRP',
      duration: '45 min',
      price: '₹4,999',
      icon: Icons.science_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeader(
            title: 'Our Services',
            subtitle: 'Expert aesthetic treatments',
            onViewAll: onViewAll,
          ),
        ),
        const SizedBox(height: 16),

        // Category cards
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _services.length,
            separatorBuilder: (_, i) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _ServiceCategoryCard(data: _services[i]),
          ),
        ),

        const SizedBox(height: 24),

        // Popular treatments list
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Popular Treatments',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkMaroon,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _popularTreatments.length,
            separatorBuilder: (_, i) => const SizedBox(width: 10),
            itemBuilder: (_, i) => _TreatmentCard(
              data: _popularTreatments[i],
              onBook: onBook,
            ),
          ),
        ),
      ],
    );
  }
}

class _ServiceCategoryCard extends StatelessWidget {
  const _ServiceCategoryCard({required this.data});
  final _ServiceData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: data.gradient,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: data.gradient.last.withValues(alpha: 0.4),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background circle
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(data.icon, color: Colors.white, size: 22),
                ),
                const Spacer(),
                Text(
                  data.title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  data.subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          if (data.tag != null)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  data.tag!,
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TreatmentCard extends StatelessWidget {
  const _TreatmentCard({required this.data, required this.onBook});
  final _TreatmentData data;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onBook,
      child: Container(
        width: 148,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.deepBrick.withValues(alpha: 0.07),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(data.icon, color: Colors.white, size: 17),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mauveLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    data.duration,
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepBrick,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              data.name,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.darkMaroon,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  data.price,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepBrick,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 12,
                    color: Colors.white,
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

// ─── Featured Products ────────────────────────────────────────────────────────

class _FeaturedProductsSection extends StatelessWidget {
  const _FeaturedProductsSection({this.onViewAll});
  final VoidCallback? onViewAll;

  static const _products = [
    _ProductData(
      id: 1001,
      name: 'Daily Barrier\nCleanser',
      concern: 'Dry & sensitive',
      price: '₹699',
      numericPrice: 699,
      tag: 'Best Seller',
    ),
    _ProductData(
      id: 1002,
      name: 'Acne Control\nSerum',
      concern: 'Acne-prone skin',
      price: '₹1,199',
      numericPrice: 1199,
      tag: 'Trending',
    ),
    _ProductData(
      id: 1003,
      name: 'Pigment Correct\nSPF 50',
      concern: 'Pigmentation',
      price: '₹899',
      numericPrice: 899,
      tag: null,
    ),
    _ProductData(
      id: 1004,
      name: 'Deep Hydra\nSerum',
      concern: 'All skin types',
      price: '₹1,499',
      numericPrice: 1499,
      tag: 'New',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeader(
            title: 'Shop Products',
            subtitle: 'Clinically backed skincare',
            onViewAll: onViewAll,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _products.length,
            separatorBuilder: (_, i) => const SizedBox(width: 14),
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
      width: 164,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBrick.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image area
          Container(
            height: 108,
            decoration: const BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (product.tag != null)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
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
              ],
            ),
          ),

          // Details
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
                      height: 1.25,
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
                          color: AppColors.deepBrick,
                        ),
                      ),
                      const Spacer(),
                      BlocBuilder<CartCubit, CartState>(
                        builder: (context, cartState) {
                          final match = cartState.items.where(
                            (it) => it.product.id == product.id,
                          );
                          final qty = match.isNotEmpty ? match.first.quantity : 0;

                          if (qty > 0) {
                            return _MiniQtyStepper(
                              qty: qty,
                              onDec: () => context
                                  .read<CartCubit>()
                                  .updateQuantity(product.id, qty - 1),
                              onInc: () =>
                                  context.read<CartCubit>().addProduct(_cartProduct),
                            );
                          }

                          return GestureDetector(
                            onTap: () {
                              context.read<CartCubit>().addProduct(_cartProduct);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${product.name.replaceAll('\n', ' ')} added',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                            },
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                gradient: AppColors.brandGradient,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.deepBrick.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                size: 18,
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

class _MiniQtyStepper extends StatelessWidget {
  const _MiniQtyStepper({
    required this.qty,
    required this.onDec,
    required this.onInc,
  });
  final int qty;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      decoration: BoxDecoration(
        color: AppColors.mauveLight,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.deepBrick.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Btn(
            icon: qty == 1
                ? Icons.delete_outline_rounded
                : Icons.remove_rounded,
            onTap: onDec,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '$qty',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.deepBrick,
              ),
            ),
          ),
          _Btn(icon: Icons.add_rounded, onTap: onInc),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: SizedBox(
        width: 28,
        height: 30,
        child: Icon(icon, size: 14, color: AppColors.deepBrick),
      ),
    );
  }
}

// ─── Skin Concerns ────────────────────────────────────────────────────────────

class _SkinConcernsSection extends StatelessWidget {
  const _SkinConcernsSection();

  static const _concerns = [
    (Icons.face_retouching_natural, 'Acne'),
    (Icons.tonality, 'Pigmentation'),
    (Icons.grain, 'Open Pores'),
    (Icons.content_cut_rounded, 'Hair Fall'),
    (Icons.wb_sunny_outlined, 'Dull Skin'),
    (Icons.auto_awesome, 'Aging'),
    (Icons.water_drop_outlined, 'Dehydration'),
    (Icons.healing_outlined, 'Scars'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.mauveLight,
            AppColors.mauveLight.withValues(alpha: 0.35),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.mediumRose.withValues(alpha: 0.3),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.manage_search_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shop by Skin Concern',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkMaroon,
                    ),
                  ),
                  Text(
                    'Find your perfect match',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.subText,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _concerns.map((c) {
              final (icon, label) = c;
              return GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepBrick.withValues(alpha: 0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 14, color: AppColors.deepBrick),
                      const SizedBox(width: 6),
                      Text(
                        label,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkMaroon,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Before & After + CTA ─────────────────────────────────────────────────────

class _BeforeAfterSection extends StatelessWidget {
  const _BeforeAfterSection({required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _SectionHeader(
            title: 'Real Results',
            subtitle: 'Verified patient outcomes',
          ),
        ),
        const SizedBox(height: 16),

        // Before/after card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepBrick.withValues(alpha: 0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Acne Reduction Treatment',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkMaroon,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.mauveLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '8 weeks',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepBrick,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _ResultPanel(
                          tag: 'BEFORE',
                          color: AppColors.subText,
                          bg: const Color(0xFFF2ECEC),
                          desc: 'Severe breakout',
                          imagePath: 'assets/images/Before.png',
                        ),
                      ),
                      Container(width: 1, color: AppColors.border),
                      Expanded(
                        child: _ResultPanel(
                          tag: 'AFTER',
                          color: AppColors.deepBrick,
                          bg: AppColors.mauveLight.withValues(alpha: 0.5),
                          desc: 'Clear, even skin',
                          imagePath: 'assets/images/After.png',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Book appointment CTA banner
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GestureDetector(
            onTap: onBook,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.deepBrick.withValues(alpha: 0.35),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    right: -10,
                    top: -20,
                    child: Opacity(
                      opacity: 0.1,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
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
                            Text(
                              'Ready to Glow?',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Book your consultation today\nand get a personalised plan.',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.8),
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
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
                                      color: AppColors.deepBrick,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 15,
                                    color: AppColors.deepBrick,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({
    required this.tag,
    required this.color,
    required this.bg,
    required this.desc,
    required this.imagePath,
  });
  final String tag;
  final Color color;
  final Color bg;
  final String desc;
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      color: bg,
      child: Column(
        children: [
          Expanded(
            child: Image.asset(
              imagePath,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, e, s) => Center(
                child: Icon(
                  Icons.image_outlined,
                  size: 36,
                  color: AppColors.subText,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: color,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 11,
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
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkMaroon,
                  letterSpacing: -0.4,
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
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Data models ──────────────────────────────────────────────────────────────

class _ServiceData {
  const _ServiceData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    this.tag,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final String? tag;
}

class _TreatmentData {
  const _TreatmentData({
    required this.name,
    required this.duration,
    required this.price,
    required this.icon,
  });
  final String name;
  final String duration;
  final String price;
  final IconData icon;
}

class _ProductData {
  const _ProductData({
    required this.id,
    required this.name,
    required this.concern,
    required this.price,
    required this.numericPrice,
    this.tag,
  });
  final int id;
  final String name;
  final String concern;
  final String price;
  final double numericPrice;
  final String? tag;
}
