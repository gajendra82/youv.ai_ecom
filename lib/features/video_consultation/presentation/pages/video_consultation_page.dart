import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import 'video_call_page.dart';

class VideoConsultationPage extends StatefulWidget {
  const VideoConsultationPage({super.key, this.isActive = true});

  final bool isActive;

  @override
  State<VideoConsultationPage> createState() => _VideoConsultationPageState();
}

class _VideoConsultationPageState extends State<VideoConsultationPage> {
  final _topicCtrl = TextEditingController();
  String _selectedSlot = '10:30 AM';
  String _selectedDoctor = 'Dr. Sharma';
  bool _starting = false;

  static const _doctors = [
    'Dr. Sharma',
    'Dr. Mehta',
    'Dr. Kapoor',
  ];

  static const _slots = [
    '10:30 AM',
    '12:00 PM',
    '03:30 PM',
    '05:00 PM',
  ];

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  String _channelForBooking() {
    final auth = context.read<AuthCubit>().state;
    final patient = auth.patientId.trim().isNotEmpty
        ? auth.patientId.trim()
        : 'guest';
    final stamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return '${AppConfig.agoraDefaultChannel}_${patient}_$stamp';
  }

  Future<void> _startConsultation() async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !mounted) return;

    if (!AppConfig.hasAgoraAppId ||
        AppConfig.agoraAppId.contains('your_agora')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add AGORA_APP_ID in .env to start video calls.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _starting = true);
    final channel = _channelForBooking();
    if (!mounted) return;
    setState(() => _starting = false);

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VideoCallPage(
          channelName: channel,
          token: AppConfig.agoraTempToken,
          title: 'Video consultation',
          doctorName: _selectedDoctor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F2),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Video consult',
                      style: YouvText.display(context)?.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Book a live consultation with our specialists.',
                      style: YouvText.meta(context)?.copyWith(
                        color: AppColors.subText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _HeroCard(onStart: _startConsultation),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _SectionCard(
                  title: 'Choose specialist',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _doctors.map((d) {
                      final selected = d == _selectedDoctor;
                      return ChoiceChip(
                        label: Text(d),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedDoctor = d),
                        selectedColor: AppColors.primaryDeep,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.primaryDeep,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: AppColors.primaryDeep.withValues(alpha: 0.25),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: _SectionCard(
                  title: 'Preferred slot',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _slots.map((s) {
                      final selected = s == _selectedSlot;
                      return ChoiceChip(
                        label: Text(s),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedSlot = s),
                        selectedColor: AppColors.tint,
                        labelStyle: TextStyle(
                          color: AppColors.primaryDeep,
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 12,
                        ),
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: selected
                              ? AppColors.primaryDeep
                              : AppColors.hairline,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: _SectionCard(
                  title: 'What do you need help with?',
                  child: TextField(
                    controller: _topicCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Skin concern, product advice, follow-up…',
                      filled: true,
                      fillColor: const Color(0xFFFFF7F8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _HowItWorks(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _starting ? null : _startConsultation,
                    child: _starting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.videocam_rounded, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Start video consultation',
                                style: YouvText.meta(context)?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7A3F47), Color(0xFFB56A74)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.videocam_rounded, color: Colors.white),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'Agora powered',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Face-to-face care, from home',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Secure HD video with your clinician. Camera & mic stay private to this call.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDeep,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: onStart,
              child: const Text(
                'Join now',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: YouvText.meta(context)?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDeep,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const steps = [
      (Icons.person_search_rounded, 'Pick a specialist'),
      (Icons.schedule_rounded, 'Choose a slot'),
      (Icons.videocam_rounded, 'Join the Agora call'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How it works',
          style: YouvText.subtitle(context)?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDeep,
          ),
        ),
        const SizedBox(height: 12),
        ...steps.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(s.$1, color: AppColors.primaryDeep, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  s.$2,
                  style: YouvText.meta(context)?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
