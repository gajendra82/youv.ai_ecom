import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  static const _services = [
    _ServiceCategory(
      title: 'Skin Treatments',
      services: [
        _ServiceItem(
          name: 'Chemical Peels',
          description: 'Exfoliate & brighten skin with medical-grade peels',
          duration: '30–45 min',
          icon: Icons.spa_outlined,
        ),
        _ServiceItem(
          name: 'Laser Skin Resurfacing',
          description: 'Reduce scars, wrinkles and uneven texture',
          duration: '45–60 min',
          icon: Icons.flash_on_outlined,
        ),
        _ServiceItem(
          name: 'Microdermabrasion',
          description: 'Gentle exfoliation for smoother, glowing skin',
          duration: '30 min',
          icon: Icons.grain_outlined,
        ),
        _ServiceItem(
          name: 'HydraFacial',
          description: 'Deep cleanse, extract and hydrate in one session',
          duration: '40 min',
          icon: Icons.water_drop_outlined,
        ),
      ],
    ),
    _ServiceCategory(
      title: 'Anti-Aging',
      services: [
        _ServiceItem(
          name: 'Botox Injections',
          description: 'Smooth fine lines and prevent wrinkle formation',
          duration: '15–20 min',
          icon: Icons.auto_fix_high_outlined,
        ),
        _ServiceItem(
          name: 'Dermal Fillers',
          description: 'Restore volume and contour to face',
          duration: '30 min',
          icon: Icons.face_retouching_natural_outlined,
        ),
        _ServiceItem(
          name: 'PRP Therapy',
          description: 'Platelet-rich plasma for natural skin rejuvenation',
          duration: '45 min',
          icon: Icons.bloodtype_outlined,
        ),
      ],
    ),
    _ServiceCategory(
      title: 'Hair Treatments',
      services: [
        _ServiceItem(
          name: 'Hair PRP',
          description: 'Stimulate hair follicles and reduce hair fall',
          duration: '45 min',
          icon: Icons.content_cut_outlined,
        ),
        _ServiceItem(
          name: 'GFC Hair Treatment',
          description: 'Growth factor concentrate for thicker hair',
          duration: '30 min',
          icon: Icons.science_outlined,
        ),
        _ServiceItem(
          name: 'Scalp Mesotherapy',
          description: 'Vitamin-infused micro-injections for scalp health',
          duration: '30 min',
          icon: Icons.healing_outlined,
        ),
      ],
    ),
    _ServiceCategory(
      title: 'Body Contouring',
      services: [
        _ServiceItem(
          name: 'CoolSculpting',
          description: 'Non-invasive fat reduction using controlled cooling',
          duration: '60 min',
          icon: Icons.ac_unit_outlined,
        ),
        _ServiceItem(
          name: 'Laser Lipolysis',
          description: 'Targeted fat reduction with laser technology',
          duration: '45 min',
          icon: Icons.fitness_center_outlined,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Our Services',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        itemCount: _services.length,
        itemBuilder: (context, catIndex) {
          final category = _services[catIndex];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (catIndex > 0) const SizedBox(height: 28),
              Text(
                category.title,
                style: GoogleFonts.poppins(
                  color: AppColors.maroon,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 12),
              ...category.services.map(
                (service) => _ServiceTile(service: service),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({required this.service});

  final _ServiceItem service;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.roseSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(service.icon, color: AppColors.maroon, size: 22),
        ),
        title: Text(
          service.name,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: AppColors.text,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              service.description,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.subText,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.schedule, size: 13, color: AppColors.subText),
                const SizedBox(width: 4),
                Text(
                  service.duration,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.subText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: AppColors.subText,
        ),
      ),
    );
  }
}

class _ServiceCategory {
  const _ServiceCategory({required this.title, required this.services});

  final String title;
  final List<_ServiceItem> services;
}

class _ServiceItem {
  const _ServiceItem({
    required this.name,
    required this.description,
    required this.duration,
    required this.icon,
  });

  final String name;
  final String description;
  final String duration;
  final IconData icon;
}
