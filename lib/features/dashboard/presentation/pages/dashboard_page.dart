import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../cart/presentation/bloc/cart_cubit.dart';
import '../../../shop/data/models/product_model.dart';
import 'book_appointment_page.dart';
import 'services_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, this.onNavigateToShop});

  final VoidCallback? onNavigateToShop;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const _DashboardHero(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: _buildSearchBar(context),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
          SliverToBoxAdapter(
            child: _QuickActionsSection(onNavigateToShop: onNavigateToShop),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
          // const SliverToBoxAdapter(child: _BookAppointmentSection()),
          // const SliverToBoxAdapter(child: SizedBox(height: 28)),
          const SliverToBoxAdapter(child: _FeaturedProductsSection()),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
          const SliverToBoxAdapter(child: _SkinConcernsSection()),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
          const SliverToBoxAdapter(child: _BeforeAfterSection()),
          const SliverToBoxAdapter(child: SizedBox(height: 48)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return GestureDetector(
      onTap: onNavigateToShop,
      child: AbsorbPointer(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search treatments, products, packages',
                  hintStyle: GoogleFonts.poppins(
                    color: AppColors.subText.withValues(alpha: 0.6),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.subText.withValues(alpha: 0.5),
                    size: 22,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                      width: 0.8,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                      width: 0.8,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.roseSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.tune_rounded,
                color: AppColors.maroon,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero();

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 380,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.roseSoft,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.roseSoft, Color(0xFFFDF5F6)],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: ClipPath(
                clipper: _WaveClipper(),
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: 80,
                  color: AppColors.background,
                ),
              ),
            ),
            Positioned(
              left: 20,
              top: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    'assets/images/youvai_logo.png',
                    height: 34,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Glow Beyond\nExpectations',
                    style: GoogleFonts.poppins(
                      color: AppColors.maroon,
                      fontWeight: FontWeight.w700,
                      fontSize: 28,
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Book dermatologist appointments and shop\n'
                    'clinically-backed skincare in one place.',
                    style: GoogleFonts.poppins(
                      color: AppColors.subText,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SizedBox(
                    width: 320,
                    height: 132,
                    child: _OffersSlider(),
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

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.6,
      size.width * 0.5,
      size.height * 0.5,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.4,
      size.width,
      size.height * 0.6,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _QuickActionsSection extends StatelessWidget {
  const _QuickActionsSection({this.onNavigateToShop});

  final VoidCallback? onNavigateToShop;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _QuickActionData(
        icon: Icons.calendar_month_outlined,
        title: 'Book Appointment',
        subtitle: 'Reserve a slot',
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
          );
        },
      ),
      _QuickActionData(
        icon: Icons.storefront_outlined,
        title: 'Shop Products',
        subtitle: 'Skincare range',
        onTap: onNavigateToShop,
      ),
      _QuickActionData(
        icon: Icons.medical_services_outlined,
        title: 'Our Services',
        subtitle: 'Treatments list',
        onTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const ServicesPage()));
        },
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.poppins(
              color: AppColors.maroon,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: actions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _QuickActionCard(data: actions[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookAppointmentSection extends StatelessWidget {
  const _BookAppointmentSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border, width: 0.8),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.maroon.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Next Available Consultation',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.subText,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Fri, 10:30 AM',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.maroon,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Dermatology consultation + personalized product plan',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.subText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.pink,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BookAppointmentPage(),
                        ),
                      );
                    },
                    child: const Text('Book Now'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.pink,
                      side: const BorderSide(color: AppColors.pink),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const BookAppointmentPage(),
                        ),
                      );
                    },
                    child: const Text('View Slots'),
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

class _FeaturedProductsSection extends StatelessWidget {
  const _FeaturedProductsSection();

  @override
  Widget build(BuildContext context) {
    const products = [
      _ProductData(
        id: 1001,
        name: 'Daily Barrier Cleanser',
        concern: 'Dry & sensitive skin',
        price: '₹699',
        numericPrice: 699,
      ),
      _ProductData(
        id: 1002,
        name: 'Acne Control Serum',
        concern: 'Acne-prone skin',
        price: '₹1,199',
        numericPrice: 1199,
      ),
      _ProductData(
        id: 1003,
        name: 'Pigment Correct SPF 50',
        concern: 'Pigmentation care',
        price: '₹899',
        numericPrice: 899,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Featured Products',
                style: GoogleFonts.poppins(
                  color: AppColors.maroon,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: GoogleFonts.poppins(
                    color: AppColors.rose,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 240,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _ProductCard(product: products[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkinConcernsSection extends StatelessWidget {
  const _SkinConcernsSection();

  @override
  Widget build(BuildContext context) {
    const concerns = [
      'Acne',
      'Pigmentation',
      'Open Pores',
      'Hair Fall',
      'Dull Skin',
      'Aging',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.roseSoft,
              AppColors.roseSoft.withValues(alpha: 0.5),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Shop by Skin Concern',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.maroon,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Discover dermatologist-picked solutions for your current concern.',
              style: GoogleFonts.poppins(
                color: AppColors.subText,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: concerns
                  .map(
                    (concern) => ActionChip(
                      onPressed: () {},
                      side: const BorderSide(color: AppColors.border),
                      backgroundColor: Colors.white,
                      label: Text(
                        concern,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _BeforeAfterSection extends StatelessWidget {
  const _BeforeAfterSection();

  @override
  Widget build(BuildContext context) {
    const results = [
      _BeforeAfterData(
        label: 'Acne Reduction',
        beforeDesc: 'Severe acne breakout',
        afterDesc: 'Clear skin after 8 weeks',
        beforeImage: 'https://picsum.photos/seed/acne_before/200/160',
        afterImage: 'https://picsum.photos/seed/acne_after/200/160',
      ),
      _BeforeAfterData(
        label: 'Pigmentation Care',
        beforeDesc: 'Dark spots & patches',
        afterDesc: 'Even-toned skin in 6 weeks',
        beforeImage: 'https://picsum.photos/seed/pigment_before/200/160',
        afterImage: 'https://picsum.photos/seed/pigment_after/200/160',
      ),
      _BeforeAfterData(
        label: 'Brightening Peel',
        beforeDesc: 'Dull complexion',
        afterDesc: 'Radiant glow post-treatment',
        beforeImage: 'https://picsum.photos/seed/bright_before/200/160',
        afterImage: 'https://picsum.photos/seed/bright_after/200/160',
      ),
      _BeforeAfterData(
        label: 'Hair Regrowth',
        beforeDesc: 'Visible hair thinning',
        afterDesc: 'Thicker growth in 12 weeks',
        beforeImage: 'https://picsum.photos/seed/hair_before/200/160',
        afterImage: 'https://picsum.photos/seed/hair_after/200/160',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Before & After Results',
            style: GoogleFonts.poppins(
              color: AppColors.maroon,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          ...results.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _BeforeAfterCard(data: r),
            ),
          ),
        ],
      ),
    );
  }
}

class _BeforeAfterCard extends StatelessWidget {
  const _BeforeAfterCard({required this.data});

  final _BeforeAfterData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.maroon.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text(
              data.label,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.maroon,
              ),
            ),
          ),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _BeforeAfterPanel(
                    tag: 'BEFORE',
                    tagColor: AppColors.subText,
                    description: data.beforeDesc,
                    bgColor: const Color(0xFFF0F0F2),
                    imageUrl: data.beforeImage,
                  ),
                ),
                Container(width: 1, color: AppColors.border),
                Expanded(
                  child: _BeforeAfterPanel(
                    tag: 'AFTER',
                    tagColor: AppColors.maroon,
                    description: data.afterDesc,
                    bgColor: AppColors.roseSoft,
                    imageUrl: data.afterImage,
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

class _BeforeAfterPanel extends StatelessWidget {
  const _BeforeAfterPanel({
    required this.tag,
    required this.tagColor,
    required this.description,
    required this.bgColor,
    this.imageUrl,
  });

  final String tag;
  final Color tagColor;
  final String description;
  final Color bgColor;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      color: bgColor,
      child: Column(
        children: [
          Expanded(
            child: imageUrl != null
                ? Image.network(
                    imageUrl!,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : const Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 32,
                      color: AppColors.subText,
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: tagColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              tag,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: tagColor,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppColors.subText),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.data});

  final _QuickActionData data;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: data.onTap,
      child: Container(
        width: 152,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: AppColors.maroon.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.roseSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(data.icon, color: AppColors.maroon, size: 18),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.subText,
                    ),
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

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final _ProductData product;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.maroon.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 90,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.roseSoft,
                  AppColors.roseSoft.withValues(alpha: 0.5),
                ],
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.image_outlined,
                size: 34,
                color: AppColors.rose,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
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
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.concern,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.subText,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(
                        product.price,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.maroon,
                        ),
                      ),
                      const Spacer(),
                      BlocBuilder<CartCubit, CartState>(
                        builder: (context, cartState) {
                          final inCart = cartState.items.any(
                            (item) => item.product.id == product.id,
                          );
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: inCart
                                ? IconButton.filled(
                                    key: const ValueKey('added'),
                                    onPressed: null,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      disabledBackgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(32, 32),
                                    ),
                                    icon: const Icon(Icons.check, size: 16),
                                  )
                                : IconButton.filled(
                                    key: const ValueKey('add'),
                                    onPressed: () {
                                      final model = ProductModel(
                                        id: product.id,
                                        title: product.name,
                                        description: product.concern,
                                        category: 'Skincare',
                                        image: '',
                                        price: product.numericPrice,
                                      );
                                      context.read<CartCubit>().addProduct(
                                        model,
                                      );
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '${product.name} added to cart',
                                            ),
                                            duration: const Duration(
                                              seconds: 1,
                                            ),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                    },
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppColors.pink,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(32, 32),
                                    ),
                                    icon: const Icon(
                                      Icons.add_shopping_cart_outlined,
                                      size: 16,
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

class _OffersSlider extends StatefulWidget {
  const _OffersSlider();

  @override
  State<_OffersSlider> createState() => _OffersSliderState();
}

class _OffersSliderState extends State<_OffersSlider> {
  static const _offers = [
    _OfferData(
      title: 'Glow Week Offer',
      subtitle: 'Up to 30% OFF on laser and peel packages',
      cta: 'Explore Offers',
    ),
    _OfferData(
      title: 'Derm-Curated Kits',
      subtitle: 'Buy 2 products and get free skin analysis',
      cta: 'Shop Kits',
    ),
    _OfferData(
      title: 'First Visit Benefit',
      subtitle: 'Complimentary consultation for new clients',
      cta: 'Claim Now',
    ),
  ];

  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            onPageChanged: (index) {
              setState(() {
                _activeIndex = index;
              });
            },
            itemCount: _offers.length,
            itemBuilder: (_, i) {
              final offer = _offers[i];
              return Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.rose.withValues(alpha: 0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.maroon.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            offer.title,
                            style: GoogleFonts.poppins(
                              color: AppColors.maroon,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            offer.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              color: AppColors.subText,
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                          Text(
                            offer.cta,
                            style: GoogleFonts.poppins(
                              color: AppColors.maroon,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: AppColors.roseSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/images/youvai_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _offers.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _activeIndex == index ? 14 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _activeIndex == index
                    ? AppColors.maroon
                    : AppColors.border,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
}

class _ProductData {
  const _ProductData({
    required this.id,
    required this.name,
    required this.concern,
    required this.price,
    required this.numericPrice,
  });

  final int id;
  final String name;
  final String concern;
  final String price;
  final double numericPrice;
}

class _OfferData {
  const _OfferData({
    required this.title,
    required this.subtitle,
    required this.cta,
  });

  final String title;
  final String subtitle;
  final String cta;
}

class _BeforeAfterData {
  const _BeforeAfterData({
    required this.label,
    required this.beforeDesc,
    required this.afterDesc,
    this.beforeImage,
    this.afterImage,
  });

  final String label;
  final String beforeDesc;
  final String afterDesc;
  final String? beforeImage;
  final String? afterImage;
}
