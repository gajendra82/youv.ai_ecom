import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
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
      gradient: [Color(0xFF663635), Color(0xFF4A2524)],
      services: [
        _ServiceData(
          name: 'Chemical Peels',
          desc: 'Exfoliate & brighten skin with medical-grade peels',
          duration: '30–45 min',
          price: '₹2,499',
          icon: Icons.spa_outlined,
          tag: 'Popular',
        ),
        _ServiceData(
          name: 'Laser Skin Resurfacing',
          desc: 'Reduce scars, wrinkles and uneven texture',
          duration: '45–60 min',
          price: '₹5,999',
          icon: Icons.flash_on_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'Microdermabrasion',
          desc: 'Gentle exfoliation for smoother, glowing skin',
          duration: '30 min',
          price: '₹1,999',
          icon: Icons.grain_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'HydraFacial',
          desc: 'Deep cleanse, extract and hydrate in one session',
          duration: '40 min',
          price: '₹3,499',
          icon: Icons.water_drop_outlined,
          tag: 'Trending',
        ),
      ],
    ),
    _CategoryData(
      title: 'Anti-Ageing',
      icon: Icons.auto_awesome,
      gradient: [Color(0xFFC89FA1), Color(0xFF8C5355)],
      services: [
        _ServiceData(
          name: 'Botox Injections',
          desc: 'Smooth fine lines and prevent wrinkle formation',
          duration: '15–20 min',
          price: '₹8,999',
          icon: Icons.auto_fix_high_outlined,
          tag: 'Top Rated',
        ),
        _ServiceData(
          name: 'Dermal Fillers',
          desc: 'Restore volume and contour to face',
          duration: '30 min',
          price: '₹12,999',
          icon: Icons.face_retouching_natural_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'PRP Therapy',
          desc: 'Platelet-rich plasma for natural skin rejuvenation',
          duration: '45 min',
          price: '₹6,499',
          icon: Icons.bloodtype_outlined,
          tag: null,
        ),
      ],
    ),
    _CategoryData(
      title: 'Hair Restoration',
      icon: Icons.content_cut_rounded,
      gradient: [Color(0xFF8C5355), Color(0xFF663635)],
      services: [
        _ServiceData(
          name: 'Hair PRP',
          desc: 'Stimulate hair follicles and reduce hair fall',
          duration: '45 min',
          price: '₹4,999',
          icon: Icons.content_cut_outlined,
          tag: 'Popular',
        ),
        _ServiceData(
          name: 'GFC Hair Treatment',
          desc: 'Growth factor concentrate for thicker hair',
          duration: '30 min',
          price: '₹5,999',
          icon: Icons.science_outlined,
          tag: 'New',
        ),
        _ServiceData(
          name: 'Scalp Mesotherapy',
          desc: 'Vitamin-infused micro-injections for scalp health',
          duration: '30 min',
          price: '₹3,499',
          icon: Icons.healing_outlined,
          tag: null,
        ),
      ],
    ),
    _CategoryData(
      title: 'Body Contouring',
      icon: Icons.fitness_center_outlined,
      gradient: [Color(0xFF4A2524), Color(0xFF8C5355)],
      services: [
        _ServiceData(
          name: 'CoolSculpting',
          desc: 'Non-invasive fat reduction using controlled cooling',
          duration: '60 min',
          price: '₹15,999',
          icon: Icons.ac_unit_outlined,
          tag: null,
        ),
        _ServiceData(
          name: 'Laser Lipolysis',
          desc: 'Targeted fat reduction with laser technology',
          duration: '45 min',
          price: '₹12,499',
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
      duration: const Duration(milliseconds: 600),
    );
    _fade = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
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
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.darkMaroon,
            foregroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.brandGradient,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -20,
                      right: -30,
                      child: Opacity(
                        opacity: 0.08,
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'Our Services',
                              style: GoogleFonts.poppins(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'Expert aesthetic & skin treatments',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.75),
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

          // ── Services list ──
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
                      // Category hero card
                      _CategoryHero(category: category),
                      const SizedBox(height: 20),
                      // Service cards
                      ...category.services.asMap().entries.map(
                        (e) => _ServiceCard(
                          service: e.value,
                          index: e.key,
                          onBook: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const BookAppointmentPage(),
                            ),
                          ),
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
              color: AppColors.deepBrick.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(
            Icons.calendar_today_rounded,
            color: Colors.white,
            size: 18,
          ),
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

// ─── Sticky Category Tabs ─────────────────────────────────────────────────────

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
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.background,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
        itemCount: categories.length,
        separatorBuilder: (_, i) => const SizedBox(width: 8),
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
                        colors: cat.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: active ? null : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: active
                      ? Colors.transparent
                      : AppColors.border,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: cat.gradient.last.withValues(alpha: 0.3),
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
                    size: 14,
                    color: active ? Colors.white : AppColors.subText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat.title,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: category.gradient,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: category.gradient.last.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(category.icon, color: Colors.white, size: 30),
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
                  ),
                ),
                Text(
                  '${category.services.length} treatments available',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              'All Certified',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Service Card ─────────────────────────────────────────────────────────────

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.index,
    required this.onBook,
  });
  final _ServiceData service;
  final int index;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBrick.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(14),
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
                            fontSize: 14.5,
                            color: AppColors.text,
                          ),
                        ),
                      ),
                      if (service.tag != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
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
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.schedule_outlined,
                        label: service.duration,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.currency_rupee_rounded,
                        label: service.price.replaceAll('₹', ''),
                        isPrice: true,
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onBook,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.deepBrick.withValues(
                                  alpha: 0.25,
                                ),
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
    this.isPrice = false,
  });
  final IconData icon;
  final String label;
  final bool isPrice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: isPrice ? AppColors.mauveLight : AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPrice
              ? AppColors.mediumRose.withValues(alpha: 0.4)
              : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 11,
            color: isPrice ? AppColors.deepBrick : AppColors.subText,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isPrice ? AppColors.deepBrick : AppColors.subText,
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
    required this.gradient,
    required this.services,
  });
  final String title;
  final IconData icon;
  final List<Color> gradient;
  final List<_ServiceData> services;
}

class _ServiceData {
  const _ServiceData({
    required this.name,
    required this.desc,
    required this.duration,
    required this.price,
    required this.icon,
    this.tag,
  });
  final String name;
  final String desc;
  final String duration;
  final String price;
  final IconData icon;
  final String? tag;
}
