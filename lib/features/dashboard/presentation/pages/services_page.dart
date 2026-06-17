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
      colors: [AppColors.primaryPink, AppColors.darkRose],
      services: [
        _ServiceData('Chemical Peels', 'Exfoliate & brighten with medical-grade acids',
            '30–45 min', '₹2,499', '94%', Icons.spa_outlined, 'Popular'),
        _ServiceData('Laser Skin Resurfacing', 'Reduce scars, wrinkles and uneven texture',
            '45–60 min', '₹5,999', '91%', Icons.flash_on_outlined, null),
        _ServiceData('Microdermabrasion', 'Gentle exfoliation for smoother, glowing skin',
            '30 min', '₹1,999', '96%', Icons.grain_outlined, null),
        _ServiceData('HydraFacial', 'Deep cleanse, extract and hydrate in one session',
            '40 min', '₹3,499', '98%', Icons.water_drop_outlined, 'Trending'),
      ],
    ),
    _CategoryData(
      title: 'Anti-Ageing',
      icon: Icons.auto_awesome,
      tagline: 'Turn back the clock',
      stat: '5 treatments',
      colors: [AppColors.gold, AppColors.bronze],
      services: [
        _ServiceData('Botox Injections', 'Smooth fine lines and prevent wrinkle formation',
            '15–20 min', '₹8,999', '97%', Icons.auto_fix_high_outlined, 'Top Rated'),
        _ServiceData('Dermal Fillers', 'Restore volume and sculpt facial contours naturally',
            '30 min', '₹12,999', '95%', Icons.face_retouching_natural_outlined, null),
        _ServiceData('PRP Therapy', 'Platelet-rich plasma for natural skin rejuvenation',
            '45 min', '₹6,499', '89%', Icons.bloodtype_outlined, null),
      ],
    ),
    _CategoryData(
      title: 'Hair Restoration',
      icon: Icons.content_cut_rounded,
      tagline: 'Regrow with confidence',
      stat: '4 treatments',
      colors: [AppColors.success, Color(0xFF3D8B5E)],
      services: [
        _ServiceData('Hair PRP', 'Stimulate follicles and reduce hair fall dramatically',
            '45 min', '₹4,999', '88%', Icons.content_cut_outlined, 'Popular'),
        _ServiceData('GFC Hair Treatment', 'Growth factor concentrate for thicker hair',
            '30 min', '₹5,999', '92%', Icons.science_outlined, 'New'),
        _ServiceData('Scalp Mesotherapy', 'Vitamin-infused micro-injections for scalp health',
            '30 min', '₹3,499', '85%', Icons.healing_outlined, null),
      ],
    ),
    _CategoryData(
      title: 'Body Contouring',
      icon: Icons.fitness_center_outlined,
      tagline: 'Sculpt your silhouette',
      stat: '3 treatments',
      colors: [AppColors.darkBgStart, AppColors.darkBgEnd],
      services: [
        _ServiceData('CoolSculpting', 'Non-invasive fat reduction using controlled cooling',
            '60 min', '₹15,999', '90%', Icons.ac_unit_outlined, null),
        _ServiceData('Laser Lipolysis', 'Targeted fat reduction with laser technology',
            '45 min', '₹12,499', '87%', Icons.fitness_center_outlined, null),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    super.dispose();
  }

  void _switchCategory(int i) {
    _entryCtrl.reset();
    setState(() => _activeCategory = i);
    _entryCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final cat = _categories[_activeCategory];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.primaryDeep,
            foregroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(gradient: AppColors.heroBgGradient),
                child: Stack(
                  children: [
                    Positioned(
                      top: -30, right: -50,
                      child: Opacity(
                        opacity: 0.08,
                        child: Container(
                          width: 200, height: 200,
                          decoration: const BoxDecoration(
                              shape: BoxShape.circle, color: AppColors.pinkLight),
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
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.aiGold.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppColors.aiGold.withValues(alpha: 0.35)),
                              ),
                              child: Text('AESTHETIC CLINIC',
                                  style: GoogleFonts.poppins(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.aiGold,
                                      letterSpacing: 1.5)),
                            ),
                            const SizedBox(height: 8),
                            Text('Our Services',
                                style: GoogleFonts.poppins(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -0.5)),
                            Text('Dermatologist-certified aesthetic treatments',
                                style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: Colors.white.withValues(alpha: 0.72))),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Category tabs
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabDelegate(
                categories: _categories,
                activeIndex: _activeCategory,
                onTap: _switchCategory),
          ),

          // Content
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
                      _CategoryHero(category: cat),
                      const SizedBox(height: 16),
                      _TrustRow(),
                      const SizedBox(height: 16),
                      ...cat.services.map((s) => _ServiceCard(
                            service: s,
                            onBook: () async {
                              final ok = await ensureAuthenticated(context);
                              if (!ok || !context.mounted) return;
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => const BookAppointmentPage()));
                            },
                          )),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6))
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final ok = await ensureAuthenticated(context);
            if (!ok || !context.mounted) return;
            Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const BookAppointmentPage()));
          },
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 18),
          label: Text('Book Appointment',
              style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
    );
  }
}

// ─── Category Tabs ────────────────────────────────────────────────────────────

class _TabDelegate extends SliverPersistentHeaderDelegate {
  _TabDelegate({required this.categories, required this.activeIndex, required this.onTap});
  final List<_CategoryData> categories;
  final int activeIndex;
  final void Function(int) onTap;

  @override double get minExtent => 62;
  @override double get maxExtent => 62;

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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: active
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: cat.colors)
                    : null,
                color: active ? null : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                    color: active ? Colors.transparent : AppColors.border),
                boxShadow: active
                    ? [
                        BoxShadow(
                            color: cat.colors.last.withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 3))
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(cat.icon,
                      size: 13, color: active ? Colors.white : AppColors.subText),
                  const SizedBox(width: 6),
                  Text(cat.title,
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? Colors.white : AppColors.text)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(_TabDelegate old) => old.activeIndex != activeIndex;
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
          colors: category.colors,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: category.colors.last.withValues(alpha: 0.30),
              blurRadius: 20,
              offset: const Offset(0, 7))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(category.icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(category.title,
                    style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3)),
                Text(category.tagline,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: Colors.white.withValues(alpha: 0.78))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _HeroBadge(category.stat),
                    const SizedBox(width: 8),
                    _HeroBadge('All Certified'),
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
  const _HeroBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Text(label,
          style: GoogleFonts.poppins(
              fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white)),
    );
  }
}

// ─── Trust Row ────────────────────────────────────────────────────────────────

class _TrustRow extends StatelessWidget {
  static const _items = [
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
        children: _items.asMap().entries.map((e) {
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
                      Text(label,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text)),
                    ],
                  ),
                ),
                if (i < _items.length - 1)
                  Container(width: 1, height: 32, color: AppColors.border),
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
              offset: const Offset(0, 5))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(16)),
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
                        child: Text(service.name,
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: AppColors.text,
                                letterSpacing: -0.2)),
                      ),
                      if (service.tag != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(service.tag!,
                              style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 0.3)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(service.desc,
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: AppColors.subText, height: 1.45)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(Icons.schedule_outlined, service.duration, false, false),
                      const SizedBox(width: 7),
                      _InfoChip(Icons.currency_rupee_rounded,
                          service.price.replaceAll('₹', ''), true, false),
                      const SizedBox(width: 7),
                      _InfoChip(Icons.verified_outlined,
                          service.successRate, false, true),
                      const Spacer(),
                      GestureDetector(
                        onTap: onBook,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3))
                            ],
                          ),
                          child: Text('Book',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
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
  const _InfoChip(this.icon, this.label, this.accent, this.green);
  final IconData icon;
  final String label;
  final bool accent;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final Color color = green
        ? AppColors.success
        : accent
            ? AppColors.primary
            : AppColors.subText;
    final Color bg = green
        ? AppColors.success.withValues(alpha: 0.08)
        : accent
            ? AppColors.pinkTint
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
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10, fontWeight: FontWeight.w600, color: color)),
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
    required this.colors,
    required this.services,
  });
  final String title;
  final IconData icon;
  final String tagline;
  final String stat;
  final List<Color> colors;
  final List<_ServiceData> services;
}

class _ServiceData {
  const _ServiceData(this.name, this.desc, this.duration, this.price,
      this.successRate, this.icon, this.tag);
  final String name;
  final String desc;
  final String duration;
  final String price;
  final String successRate;
  final IconData icon;
  final String? tag;
}
