import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../../auth/auth_gate.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../model/patient_appointment_model.dart';
import '../../../dashboard/presentation/pages/book_appointment_page.dart';
import '../appointments_refresh.dart';
import '../cubit/appointment_cubit.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key, this.isActive = true});

  /// True when this tab is the visible child of [IndexedStack].
  final bool isActive;

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onBecameVisible(reason: 'initial-active'),
      );
    }
  }

  void _onBecameVisible({required String reason}) {
    if (!mounted || !widget.isActive) return;
    refreshAppointmentsIfAuthenticated(context, reason: reason);
  }

  void _loadAppointments() {
    _onBecameVisible(reason: 'manual-retry');
  }

  Future<void> _book(BuildContext context) async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BookAppointmentPage()),
    );
    if (!context.mounted) return;
    _onBecameVisible(reason: 'return-from-booking');
  }

  Future<void> _login(BuildContext context) async {
    final ok = await ensureAuthenticated(context);
    if (!ok || !context.mounted) return;
    _onBecameVisible(reason: 'post-login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, auth) {
            if (!auth.isLoggedIn) {
              return _LoginRequiredView(onLogin: () => _login(context));
            }

            return BlocBuilder<AppointmentCubit, AppointmentState>(
                builder: (context, state) {
                  final upcoming = _upcoming(state.patientAppointments);
                  final past = _past(state.patientAppointments);

                  return CustomScrollView(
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
                        _UpcomingSection(
                          loading: state.loadingAppointments,
                          error: state.appointmentsError,
                          upcoming: upcoming,
                          onBook: () => _book(context),
                          onRetry: _loadAppointments,
                        ),
                        const SizedBox(height: 22),
                        _SectionTitle(
                          kicker: 'History',
                          title: 'Past consultations',
                          actionLabel: past.isEmpty ? '' : '${past.length}',
                          onAction: () {},
                        ),
                        const SizedBox(height: 12),
                        _PastSection(
                          loading: state.loadingAppointments,
                          past: past,
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
                ],
              );
                },
              );
          },
        ),
      ),
    );
  }

  List<PatientAppointmentModel> _upcoming(
    List<PatientAppointmentModel> all,
  ) {
    final list = all.where((a) => a.isUpcoming).toList();
    list.sort((a, b) {
      final aStart = a.startsAt;
      final bStart = b.startsAt;
      if (aStart == null || bStart == null) return 0;
      return aStart.compareTo(bStart);
    });
    return list;
  }

  List<PatientAppointmentModel> _past(List<PatientAppointmentModel> all) {
    final list = all.where((a) => !a.isUpcoming).toList();
    list.sort((a, b) {
      final aStart = a.startsAt;
      final bStart = b.startsAt;
      if (aStart == null || bStart == null) return 0;
      return bStart.compareTo(aStart);
    });
    return list;
  }
}

class _LoginRequiredView extends StatelessWidget {
  const _LoginRequiredView({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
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
                  'Sign in to view and manage your consultations.',
                  style: YouvText.meta(context)?.copyWith(color: AppColors.subText),
                ),
                const Spacer(),
                Container(
                  width: double.infinity,
                  decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Login required',
                        style: YouvText.subtitle(context)?.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your upcoming and past appointments appear here after you sign in.',
                        style: YouvText.meta(context),
                      ),
                      const SizedBox(height: 16),
                      YouvPrimaryButton(
                        label: 'Sign in',
                        onTap: onLogin,
                        trailing: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ],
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
        if (actionLabel.isNotEmpty)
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

class _UpcomingSection extends StatelessWidget {
  const _UpcomingSection({
    required this.loading,
    required this.error,
    required this.upcoming,
    required this.onBook,
    required this.onRetry,
  });

  final bool loading;
  final String? error;
  final List<PatientAppointmentModel> upcoming;
  final VoidCallback onBook;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading && upcoming.isEmpty) {
      return const _LoadingCard();
    }

    if (error != null && upcoming.isEmpty) {
      return _ErrorCard(message: error!, onRetry: onRetry);
    }

    if (upcoming.isEmpty) {
      return _EmptyUpcomingCard(onBook: onBook);
    }

    return Column(
      children: [
        for (var i = 0; i < upcoming.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _AppointmentCard(appointment: upcoming[i], isUpcoming: true),
        ],
      ],
    );
  }
}

class _PastSection extends StatelessWidget {
  const _PastSection({required this.loading, required this.past});

  final bool loading;
  final List<PatientAppointmentModel> past;

  @override
  Widget build(BuildContext context) {
    if (loading && past.isEmpty) {
      return const _LoadingCard();
    }

    if (past.isEmpty) {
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
              "Once you complete consultations, we'll keep notes, outcomes, and progress in a calm journal view.",
              style: YouvText.meta(context),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < past.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _AppointmentCard(appointment: past[i], isUpcoming: false),
        ],
      ],
    );
  }
}

class _EmptyUpcomingCard extends StatelessWidget {
  const _EmptyUpcomingCard({required this.onBook});
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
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
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.isUpcoming,
  });

  final PatientAppointmentModel appointment;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context) {
    final servicesLabel = appointment.servicesLabel.isNotEmpty
        ? appointment.servicesLabel
        : appointment.primaryServiceName;

    return Container(
      decoration: YouvSurfaces.card(radius: YouvRadii.xl),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(YouvRadii.s),
                  border: Border.all(color: AppColors.hairline),
                ),
                child: Icon(
                  isUpcoming
                      ? Icons.event_available_outlined
                      : Icons.history_rounded,
                  color: AppColors.text,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      servicesLabel,
                      style: YouvText.subtitle(context)
                          ?.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${appointment.formattedDate} · ${appointment.formattedTime}',
                      style: YouvText.meta(context),
                    ),
                    if (appointment.roomName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        appointment.roomName,
                        style: YouvText.meta(context)
                            ?.copyWith(color: AppColors.subText),
                      ),
                    ],
                  ],
                ),
              ),
              if (appointment.statusName.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isUpcoming
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(YouvRadii.pill),
                    border: Border.all(
                      color: isUpcoming
                          ? AppColors.primary.withValues(alpha: 0.35)
                          : AppColors.hairline,
                    ),
                  ),
                  child: Text(
                    appointment.statusName,
                    style: YouvText.meta(context)?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: isUpcoming ? AppColors.darkRose : AppColors.subText,
                    ),
                  ),
                ),
            ],
          ),
          if (appointment.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              appointment.notes,
              style: YouvText.meta(context)?.copyWith(color: AppColors.subText),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
      padding: const EdgeInsets.symmetric(vertical: 32),
      alignment: Alignment.center,
      child: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: YouvSurfaces.inset(radius: YouvRadii.xl),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: YouvText.meta(context)),
          const SizedBox(height: 12),
          YouvPrimaryButton(label: 'Retry', onTap: onRetry),
        ],
      ),
    );
  }
}
