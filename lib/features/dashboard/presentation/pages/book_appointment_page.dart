import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/auth_gate.dart';

class BookAppointmentPage extends StatefulWidget {
  const BookAppointmentPage({super.key});

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  DateTime _selectedDate = DateTime.now();
  int _selectedSlotIndex = -1;

  static const _timeSlots = [
    '09:00 AM',
    '09:30 AM',
    '10:00 AM',
    '10:30 AM',
    '11:00 AM',
    '11:30 AM',
    '02:00 PM',
    '02:30 PM',
    '03:00 PM',
    '03:30 PM',
    '04:00 PM',
    '04:30 PM',
  ];

  static const _consultationTypes = [
    _ConsultationType(
      title: 'General Dermatology',
      subtitle: 'Skin check-up & diagnosis',
      duration: '30 min',
      icon: Icons.medical_services_outlined,
    ),
    _ConsultationType(
      title: 'Acne & Scar Treatment',
      subtitle: 'Targeted acne solutions',
      duration: '45 min',
      icon: Icons.healing_outlined,
    ),
    _ConsultationType(
      title: 'Anti-Aging Consultation',
      subtitle: 'Wrinkles, fine lines & lifting',
      duration: '45 min',
      icon: Icons.auto_fix_high_outlined,
    ),
    _ConsultationType(
      title: 'Hair Loss Consultation',
      subtitle: 'PRP, GFC & scalp therapy',
      duration: '30 min',
      icon: Icons.content_cut_outlined,
    ),
    _ConsultationType(
      title: 'Pigmentation Treatment',
      subtitle: 'Dark spots, melasma & peels',
      duration: '45 min',
      icon: Icons.face_retouching_natural_outlined,
    ),
  ];

  int _selectedTypeIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Book Appointment',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Select Consultation Type',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.maroon,
            ),
          ),
          const SizedBox(height: 12),
          ..._consultationTypes.asMap().entries.map((entry) {
            final i = entry.key;
            final type = entry.value;
            final selected = i == _selectedTypeIndex;
            return GestureDetector(
              onTap: () => setState(() => _selectedTypeIndex = i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? AppColors.roseSoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? AppColors.maroon : AppColors.border,
                    width: selected ? 1.5 : 0.8,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: AppColors.maroon.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: selected
                          ? Colors.white
                          : AppColors.roseSoft,
                      child: Icon(type.icon, color: AppColors.maroon, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            type.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.subText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : AppColors.roseSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        type.duration,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.maroon,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          Text(
            'Pick a Date',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.maroon,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 14,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final date = DateTime.now().add(Duration(days: i));
                final selected =
                    _selectedDate.day == date.day &&
                    _selectedDate.month == date.month;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDate = date),
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.maroon : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected ? AppColors.maroon : AppColors.border,
                        width: 0.8,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _weekday(date.weekday),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? Colors.white70
                                : AppColors.subText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : AppColors.text,
                          ),
                        ),
                        Text(
                          _month(date.month),
                          style: TextStyle(
                            fontSize: 11,
                            color: selected
                                ? Colors.white70
                                : AppColors.subText,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Available Time Slots',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.maroon,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _timeSlots.asMap().entries.map((entry) {
              final i = entry.key;
              final slot = entry.value;
              final selected = i == _selectedSlotIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedSlotIndex = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.maroon : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.maroon : AppColors.border,
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    slot,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.text,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.pink,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _selectedSlotIndex >= 0
                ? () async {
                    final loggedIn = await ensureAuthenticated(context);
                    if (!loggedIn || !context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Appointment booked successfully!'),
                      ),
                    );
                    Navigator.of(context).pop();
                  }
                : null,
            child: const Text(
              'Confirm Appointment',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _weekday(int day) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[day - 1];
  }

  String _month(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[m - 1];
  }
}

class _ConsultationType {
  const _ConsultationType({
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String duration;
  final IconData icon;
}
