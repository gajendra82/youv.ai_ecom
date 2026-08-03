import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../shop/data/models/product_model.dart';
import 'book_appointment_page.dart';

/// Full-screen service details with image gallery and complete description.
class ServiceDetailsPage extends StatefulWidget {
  const ServiceDetailsPage({super.key, required this.service});

  final ProductModel service;

  @override
  State<ServiceDetailsPage> createState() => _ServiceDetailsPageState();
}

class _ServiceDetailsPageState extends State<ServiceDetailsPage> {
  final _pageCtrl = PageController();
  int _page = 0;

  ProductModel get service => widget.service;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _book() async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gallery = service.galleryImages;
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 320 + topPad,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _ImageGallery(
                        controller: _pageCtrl,
                        images: gallery,
                        onPageChanged: (i) => setState(() => _page = i),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 72,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.background.withValues(alpha: 0.95),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (gallery.length > 1)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 18,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(gallery.length, (i) {
                              final active = i == _page;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                width: active ? 18 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primaryDeep
                                      : Colors.white.withValues(alpha: 0.75),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              );
                            }),
                          ),
                        ),
                      Positioned(
                        top: topPad + 8,
                        left: 12,
                        child: _RoundIconButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tint,
                          borderRadius: BorderRadius.circular(YouvRadii.pill),
                        ),
                        child: Text(
                          service.displayCategory,
                          style: YouvText.meta(context)?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkRose,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        service.title,
                        style: YouvText.display(context)?.copyWith(
                          fontSize: 28,
                          height: 1.15,
                        ),
                      ),
                      if (service.brand.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          service.brand,
                          style: YouvText.meta(context)?.copyWith(
                            color: AppColors.subText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (service.price > 0)
                        Text(
                          '₹ ${service.price.toStringAsFixed(0)}',
                          style: YouvText.subtitle(context)?.copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepBrick,
                          ),
                        ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (service.sku.isNotEmpty)
                            _MetaChip(
                              icon: Icons.qr_code_2_rounded,
                              label: 'SKU ${service.sku}',
                            ),
                          if (service.unit.isNotEmpty)
                            _MetaChip(
                              icon: Icons.inventory_2_outlined,
                              label: service.unit,
                            ),
                          if (gallery.isNotEmpty)
                            _MetaChip(
                              icon: Icons.photo_library_outlined,
                              label:
                                  '${gallery.length} photo${gallery.length == 1 ? '' : 's'}',
                            ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'About this service',
                        style: YouvText.subtitle(context)?.copyWith(
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: YouvSurfaces.card(
                          radius: YouvRadii.l,
                          shadows: context.youv.shadowSoft,
                        ),
                        child: Text(
                          service.description.isNotEmpty
                              ? service.description
                              : 'No description available for this service yet.',
                          style: YouvText.body(context)?.copyWith(
                            height: 1.55,
                            color: service.description.isEmpty
                                ? AppColors.subText
                                : AppColors.text,
                          ),
                        ),
                      ),
                      if (gallery.length > 1) ...[
                        const SizedBox(height: 28),
                        Text(
                          'Gallery',
                          style: YouvText.subtitle(context)?.copyWith(
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 96,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: gallery.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, i) {
                              final active = i == _page;
                              return GestureDetector(
                                onTap: () {
                                  _pageCtrl.animateToPage(
                                    i,
                                    duration: const Duration(milliseconds: 280),
                                    curve: Curves.easeOutCubic,
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 96,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(YouvRadii.m),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.primaryDeep
                                          : AppColors.hairline,
                                      width: active ? 2 : 1,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(YouvRadii.m - 1),
                                    child: Image.network(
                                      gallery[i],
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(
                                        color: AppColors.surfaceMuted,
                                        child: const Icon(
                                          Icons.broken_image_outlined,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      Text(
                        'What’s included',
                        style: YouvText.subtitle(context)?.copyWith(
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _IncludeRow(
                        icon: Icons.verified_outlined,
                        title: 'Expert consultation',
                        subtitle: 'Reviewed by certified specialists',
                      ),
                      const SizedBox(height: 10),
                      const _IncludeRow(
                        icon: Icons.spa_outlined,
                        title: 'Personalized care',
                        subtitle: 'Plan tailored to your skin goals',
                      ),
                      const SizedBox(height: 10),
                      const _IncludeRow(
                        icon: Icons.schedule_outlined,
                        title: 'Flexible scheduling',
                        subtitle: 'Book a slot that works for you',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.of(context).padding.bottom,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.hairline),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkRose.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Starting at',
                          style: YouvText.meta(context)?.copyWith(
                            fontSize: 11,
                            color: AppColors.subText,
                          ),
                        ),
                        Text(
                          service.price > 0
                              ? '₹ ${service.price.toStringAsFixed(0)}'
                              : 'On request',
                          style: YouvText.subtitle(context)?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryDeep,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _book,
                    child: const Text('Book now'),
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

class _ImageGallery extends StatelessWidget {
  const _ImageGallery({
    required this.controller,
    required this.images,
    required this.onPageChanged,
  });

  final PageController controller;
  final List<String> images;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.tint, AppColors.lightPink, Colors.white],
          ),
        ),
        child: const Center(
          child: Icon(
            Icons.spa_outlined,
            size: 64,
            color: AppColors.primaryDeep,
          ),
        ),
      );
    }

    return PageView.builder(
      controller: controller,
      itemCount: images.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, i) {
        return Image.network(
          images[i],
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: AppColors.surfaceMuted,
            child: const Center(
              child: Icon(Icons.broken_image_outlined, size: 40),
            ),
          ),
        );
      },
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 18, color: AppColors.text),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(YouvRadii.pill),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.subText),
          const SizedBox(width: 6),
          Text(
            label,
            style: YouvText.meta(context)?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncludeRow extends StatelessWidget {
  const _IncludeRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: YouvSurfaces.card(radius: YouvRadii.l),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryDeep, size: 20),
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
