import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/auth_gate.dart';
import 'book_appointment_page.dart';

class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key});

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage>
    with TickerProviderStateMixin {
  late final AnimationController _entryCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  int _activeCategory = 0;

  static const _categories = [
    _CategoryData(
      title: 'Skin Treatments',
      icon: Icons.face_retouching_natural,
      tagline: 'Medical-grade facial care',
      stat: '8 treatments',
      gradient: [Color(0xFF5A3F38), Color(0xFF4A3530)],
      services: [
        _ServiceData(
          name: 'Chemical Peels',
          desc: 'Exfoliate & brighten skin with medical-grade acids',
          duration: '30–45 min',
          price: '₹2,499',
          successRate: '94%',
          icon: Icons.spa_outlined,
          tag: 'Popular',
        ),
        _ServiceData(
          name: 'Laser Skin Resurfacing',
          desc: 'Reduce scars, wrinkles and uneven texture with precision laser',
          duration: '45–60 min',
          price: '₹5,999',
          successRate: '91%',
          icon: Icons.flash_on_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'Microdermabrasion',
          desc: 'Gentle exfoliation for smoother, glowing skin',
          duration: '30 min',
          price: '₹1,999',
          successRate: '96%',
          icon: Icons.grain_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'HydraFacial',
          desc: 'Deep cleanse, extract and hydrate in one premium session',
          duration: '40 min',
          price: '₹3,499',
          successRate: '98%',
          icon: Icons.water_drop_outlined,
          tag: 'Trending',
        ),
      ],
    ),
    _CategoryData(
      title: 'Anti-Ageing',
      icon: Icons.auto_awesome,
      tagline: 'Turn back the clock',
      stat: '5 treatments',
      gradient: [Color(0xFFB8956A), Color(0xFF9A7048)],
      services: [
        _ServiceData(
          name: 'Botox Injections',
          desc: 'Smooth fine lines and prevent wrinkle formation',
          duration: '15–20 min',
          price: '₹8,999',
          successRate: '97%',
          icon: Icons.auto_fix_high_outlined,
          tag: 'Top Rated',
        ),
        _ServiceData(
          name: 'Dermal Fillers',
          desc: 'Restore lost volume and sculpt facial contours naturally',
          duration: '30 min',
          price: '₹12,999',
          successRate: '95%',
          icon: Icons.face_retouching_natural_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'PRP Therapy',
          desc: 'Platelet-rich plasma for natural skin rejuvenation',
          duration: '45 min',
          price: '₹6,499',
          successRate: '89%',
          icon: Icons.bloodtype_outlined,
          tag: null,
        ),
      ],
    ),
    _CategoryData(
      title: 'Hair Restoration',
      icon: Icons.content_cut_rounded,
      tagline: 'Regrow with confidence',
      stat: '4 treatments',
      gradient: [Color(0xFF3A7D44), Color(0xFF2D6035)],
      services: [
        _ServiceData(
          name: 'Hair PRP',
          desc: 'Stimulate hair follicles and dramatically reduce hair fall',
          duration: '45 min',
          price: '₹4,999',
          successRate: '88%',
          icon: Icons.content_cut_outlined,
          tag: 'Popular',
        ),
        _ServiceData(
          name: 'GFC Hair Treatment',
          desc: 'Growth factor concentrate for visibly thicker, denser hair',
          duration: '30 min',
          price: '₹5,999',
          successRate: '92%',
          icon: Icons.science_outlined,
          tag: 'New',
        ),
        _ServiceData(
          name: 'Scalp Mesotherapy',
          desc: 'Vitamin-infused micro-injections for scalp health',
          duration: '30 min',
          price: '₹3,499',
          successRate: '85%',
          icon: Icons.healing_outlined,
          tag: null,
        ),
      ],
    ),
    _CategoryData(
      title: 'Body Contouring',
      icon: Icons.fitness_center_outlined,
      tagline: 'Sculpt your silhouette',
      stat: '3 treatments',
      gradient: [Color(0xFF5B4AB0), Color(0xFF4A3A9A)],
      services: [
        _ServiceData(
          name: 'CoolSculpting',
          desc: 'Non-invasive fat reduction using controlled cooling technology',
          duration: '60 min',
          price: '₹15,999',
          successRate: '90%',
          icon: Icons.ac_unit_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'Laser Lipolysis',
          desc: 'Targeted fat reduction with precision laser energy',
          duration: '45 min',
          price: '₹12,499',
          successRate: '87%',
          icon: Icons.fitness_center_outlined,
          tag: null,
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  void _switchCategory(int index) {
    _entryCtrl.reset();
    setState(() => _activeCategory = index);
    _entryCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final category = _categories[_activeCategory];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Header ──
          SliverAppBar(
            expandedHeight: 170,
            pinned: true,
            backgroundColor: AppColors.darkMaroon,
            foregroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroBgGradient,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -30,
                      right: -50,
                      child: Opacity(
                        opacity: 0.07,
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
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 52, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.aiGold.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AppColors.aiGold.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                'AESTHETIC CLINIC',
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.aiGold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Our Services',
                              style: GoogleFonts.poppins(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'Dermatologist-certified aesthetic treatments',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Category tabs ──
          SliverPersistentHeader(
            pinned: true,
            delegate: _CategoryTabDelegate(
              categories: _categories,
              activeIndex: _activeCategory,
              onTap: _switchCategory,
            ),
          ),

          // ── Content ──
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category hero banner
                      _CategoryHero(category: category),
                      const SizedBox(height: 20),
                      // Trust badges
                      _TrustBadges(),
                      const SizedBox(height: 20),
                      // Service cards
                      ...category.services.asMap().entries.map(
                            (e) => _ServiceCard(
                              service: e.value,
                              onBook: () async {
                                final ok = await ensureAuthenticated(context);
                                if (!ok || !context.mounted) return;
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => const BookAppointmentPage(),
                                ));
                              },
                            ),
                          ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Book CTA FAB ──
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.38),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final ok = await ensureAuthenticated(context);
            if (!ok || !context.mounted) return;
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
            );
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.calendar_today_rounded,
              color: Colors.white, size: 18),
          label: Text(
            'Book Appointment',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Category Tabs ────────────────────────────────────────────────────────────

class _CategoryTabDelegate extends SliverPersistentHeaderDelegate {
  _CategoryTabDelegate({
    required this.categories,
    required this.activeIndex,
    required this.onTap,
  });

  final List<_CategoryData> categories;
  final int activeIndex;
  final void Function(int) onTap;

  @override
  double get minExtent => 62;
  @override
  double get maxExtent => 62;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final active = i == activeIndex;
          return GestureDetector(
            onTap: () => onTap(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: active
                    ? LinearGradient(
                        colors: cat.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: active ? null : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: active ? Colors.transparent : AppColors.border,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color:
                              cat.gradient.last.withValues(alpha: 0.28),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cat.icon,
                    size: 13,
                    color: active ? Colors.white : AppColors.subText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat.title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight:
                          active ? FontWeight.w700 : FontWeight.w500,
                      color: active ? Colors.white : AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(_CategoryTabDelegate old) =>
      old.activeIndex != activeIndex;
}

// ─── Category Hero ────────────────────────────────────────────────────────────

class _CategoryHero extends StatelessWidget {
  const _CategoryHero({required this.category});
  final _CategoryData category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: category.gradient,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: category.gradient.last.withValues(alpha: 0.32),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(category.icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.title,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  category.tagline,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _HeroBadge(label: category.stat),
                    const SizedBox(width: 8),
                    _HeroBadge(label: 'All Certified'),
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

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ─── Trust Badges ─────────────────────────────────────────────────────────────

class _TrustBadges extends StatelessWidget {
  static const _badges = [
    (Icons.verified_outlined, 'Board Certified'),
    (Icons.science_outlined, 'Clinically Tested'),
    (Icons.medical_services_outlined, 'MBBS Doctors'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: _badges.asMap().entries.map((e) {
          final i = e.key;
          final (icon, label) = e.value;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Icon(icon, size: 18, color: AppColors.primary),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < _badges.length - 1)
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

// ─── Service Card ─────────────────────────────────────────────────────────────

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onBook});
  final _ServiceData service;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(service.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          service.name,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.text,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      if (service.tag != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            service.tag!,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    service.desc,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.subText,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.schedule_outlined,
                        label: service.duration,
                      ),
                      const SizedBox(width: 7),
                      _InfoChip(
                        icon: Icons.currency_rupee_rounded,
                        label: service.price.replaceAll('₹', ''),
                        accent: true,
                      ),
                      const SizedBox(width: 7),
                      _InfoChip(
                        icon: Icons.verified_outlined,
                        label: '${service.successRate} success',
                        accent: false,
                        greenAccent: true,
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onBook,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary
                                    .withValues(alpha: 0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            'Book',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.accent = false,
    this.greenAccent = false,
  });
  final IconData icon;
  final String label;
  final bool accent;
  final bool greenAccent;

  @override
  Widget build(BuildContext context) {
    final Color color = greenAccent
        ? AppColors.success
        : accent
            ? AppColors.primary
            : AppColors.subText;
    final Color bg = greenAccent
        ? AppColors.success.withValues(alpha: 0.08)
        : accent
            ? AppColors.surfaceTint
            : AppColors.background;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Data Models ─────────────────────────────────────────────────────────────

class _CategoryData {
  const _CategoryData({
    required this.title,
    required this.icon,
    required this.tagline,
    required this.stat,
    required this.gradient,
    required this.services,
  });
  final String title;
  final IconData icon;
  final String tagline;
  final String stat;
  final List<Color> gradient;
  final List<_ServiceData> services;
}

class _ServiceData {
  const _ServiceData({
    required this.name,
    required this.desc,
    required this.duration,
    required this.price,
    required this.successRate,
    required this.icon,
    this.tag,
  });
  final String name;
  final String desc;
  final String duration;
  final String price;
  final String successRate;
  final IconData icon;
  final String? tag;
}
