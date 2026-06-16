import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../dashboard/presentation/pages/book_appointment_page.dart';
import '../cubit/appointment_cubit.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  Future<void> _book(BuildContext context) async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Appointments',
                            style: YouvText.display(context)
                                ?.copyWith(fontSize: 34, height: 1.02),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Luxury, clinical consultations—scheduled with calm.',
                            style: YouvText.meta(context)
                                ?.copyWith(color: AppColors.subText),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    YouvIconButton(
                      icon: Icons.add_rounded,
                      semanticLabel: 'Book appointment',
                      onTap: () => _book(context),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: YouvSpacing.x20)),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    _SectionTitle(
                      kicker: 'Concierge',
                      title: 'Upcoming',
                      actionLabel: 'Book',
                      onAction: () => _book(context),
                    ),
                    const SizedBox(height: 12),
                    _UpcomingCard(onBook: () => _book(context)),
                    const SizedBox(height: 22),
                    _SectionTitle(
                      kicker: 'Care plan',
                      title: 'Recommended treatments',
                      actionLabel: 'Explore',
                      onAction: () {},
                    ),
                    const SizedBox(height: 12),
                    _TreatmentSuggestion(),
                    const SizedBox(height: 22),
                    _SectionTitle(
                      kicker: 'History',
                      title: 'Past consultations',
                      actionLabel: 'See all',
                      onAction: () {},
                    ),
                    const SizedBox(height: 12),
                    _HistoryPlaceholder(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.kicker,
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });
  final String kicker;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kicker,
                style: YouvText.meta(context)?.copyWith(
                  color: AppColors.subText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: YouvText.subtitle(context)?.copyWith(
                  fontSize: 18,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onAction,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              actionLabel,
              style: YouvText.meta(context)?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.subText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppointmentCubit, AppointmentState>(
      builder: (context, state) {
        final hasUpcoming = false; // API integration later: display next appointment.
        if (!hasUpcoming) {
          return Container(
            decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(YouvRadii.s),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: const Icon(Icons.calendar_month_outlined,
                          color: AppColors.text),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('No appointment scheduled',
                              style: YouvText.subtitle(context)
                                  ?.copyWith(fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(
                            'Book a dermatologist-led consult in under a minute.',
                            style: YouvText.meta(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                YouvPrimaryButton(
                  label: 'Book an appointment',
                  onTap: onBook,
                  trailing: const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 18),
                ),
              ],
            ),
          );
        }

        return Container(
          decoration: YouvSurfaces.card(radius: YouvRadii.xl),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          child: Text('Upcoming appointment UI goes here.',
              style: YouvText.meta(context)),
        );
      },
    );
  }
}

class _TreatmentSuggestion extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: YouvSurfaces.card(radius: YouvRadii.xl),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(YouvRadii.l),
            ),
            child: const Icon(Icons.spa_outlined, color: AppColors.text),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Barrier recovery consult',
                    style:
                        YouvText.subtitle(context)?.copyWith(fontSize: 16)),
                const SizedBox(height: 4),
                Text('Why: persistent dryness + sensitivity signals this week.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: YouvText.meta(context)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.chevron_right_rounded, color: AppColors.subText),
        ],
      ),
    );
  }
}

class _HistoryPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: YouvSurfaces.card(radius: YouvRadii.xl),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your timeline will appear here.',
              style: YouvText.subtitle(context)?.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            'Once you complete consultations, we’ll keep notes, outcomes, and progress in a calm journal view.',
            style: YouvText.meta(context),
          ),
        ],
      ),
    );
  }
}

