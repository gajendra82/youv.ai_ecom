import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

import '../../../../core/theme/app_theme.dart';
import '../../../appoinments/model/doctor_model.dart';
import '../../../appoinments/model/room_model.dart';
import '../../../appoinments/model/service_model.dart';
import '../../../appoinments/model/slot_model.dart';
import '../../../appoinments/presentation/cubit/appointment_cubit.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';

class BookAppointmentPage extends StatefulWidget {
  const BookAppointmentPage({super.key});

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  void _bootstrap() {
    final auth = context.read<AuthCubit>().state;
    final cubit = context.read<AppointmentCubit>();
    cubit.loadServices(
      patientId: auth.patientId,
      docexaUserMapId: auth.docexaUserMapId,
    );
    cubit.loadDoctors(docexaUserMapId: auth.docexaUserMapId);
    cubit.loadRooms();
  }

  Future<void> _confirmAppointment() async {
    final auth = context.read<AuthCubit>().state;
    await context.read<AppointmentCubit>().bookAppointment(
      patientId: auth.patientId,
      docexaUserMapId: auth.docexaUserMapId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppointmentCubit, AppointmentState>(
      listenWhen: (prev, curr) =>
          curr.booked != prev.booked || curr.errorMessage != prev.errorMessage,
      listener: (context, state) {
        if (state.booked) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Appointment booked successfully!')),
          );
          context.read<AppointmentCubit>().resetBookedFlag();
          Navigator.of(context).pop();
        }
        if (state.errorMessage != null && !state.loadingServices &&
            !state.loadingDoctors && !state.loadingSlots && !state.booking) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Colors.red.shade700,
            ),
          );
          context.read<AppointmentCubit>().clearError();
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      InkResponse(
                        onTap: () => Navigator.of(context).pop(),
                        radius: 24,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.hairline),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              size: 18, color: AppColors.text),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Scheduling your\nwellness experience',
                          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                fontSize: 26,
                                height: 1.05,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 130),
                    children: [
                      _sectionTitle('Consultation'),
                      const SizedBox(height: 12),
                      _SurfaceCard(child: _ServicesSection(state: state)),
                      const SizedBox(height: 18),
                      _sectionTitle('Specialist'),
                      const SizedBox(height: 12),
                      _SurfaceCard(child: _DoctorsSection(state: state)),
                      const SizedBox(height: 18),
                      _sectionTitle('Room'),
                      const SizedBox(height: 12),
                      _SurfaceCard(child: _RoomsSection(state: state)),
                      const SizedBox(height: 18),
                      _sectionTitle('Date'),
                      const SizedBox(height: 12),
                      _SurfaceCard(
                        child: _DatePicker(
                          selectedDate: state.selectedDate,
                          onDateSelected: (d) =>
                              context.read<AppointmentCubit>().selectDate(d),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _sectionTitle('Time'),
                      const SizedBox(height: 12),
                      _SurfaceCard(child: _SlotsSection(state: state)),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    MediaQuery.of(context).padding.bottom > 0
                        ? MediaQuery.of(context).padding.bottom
                        : 18,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: AppColors.hairline, width: 1)),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: state.canBook && !state.booking
                          ? _confirmAppointment
                          : null,
                      child: state.booking
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('Confirm appointment'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
      );
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.hairline, width: 1),
      ),
      child: child,
    );
  }
}

// ── Services ──────────────────────────────────────────────────────────────────

class _ServicesSection extends StatefulWidget {
  const _ServicesSection({required this.state});
  final AppointmentState state;

  @override
  State<_ServicesSection> createState() => _ServicesSectionState();
}

class _ServicesSectionState extends State<_ServicesSection> {
  String? _selectedCategory;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  Timer? _debounce;
  bool _expanded = true;

  List<String> _categories(List<ServiceModel> services) {
    final seen = <String>{};
    final out = <String>[];
    for (final s in services) {
      final c = s.category;
      if (c.isNotEmpty && seen.add(c)) out.add(c);
    }
    return out;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String v) {
    // Debounce to keep typing silky-smooth on web/low-end devices.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() => _query = v);
    });
  }

  void _selectService(ServiceModel s) {
    FocusScope.of(context).unfocus();
    context.read<AppointmentCubit>().selectService(s);
    setState(() {
      _searchCtrl.clear();
      _query = '';
      // Keep list visible for multi-select; we collapse only when user is done.
      // They can also collapse via the "Done" action in the selected header.
      // Keep category context aligned with the selection.
      if (s.category.isNotEmpty) _selectedCategory = s.category;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;

    if (state.loadingServices) return const _LoadingCard();

    if (state.services.isEmpty) {
      return _EmptyCard(
        message: state.errorMessage ?? 'No services available.',
        onRetry: () {
          final auth = context.read<AuthCubit>().state;
          context.read<AppointmentCubit>().loadServices(
                patientId: auth.patientId,
                docexaUserMapId: auth.docexaUserMapId,
              );
        },
      );
    }

    final categories = _categories(state.services);
    final hasConcerns = categories.isNotEmpty;

    final q = _query.trim().toLowerCase();

    // Base list:
    // - If user is searching, search across ALL services (even if no concern chip selected)
    // - Otherwise, follow concern filtering rules
    List<ServiceModel> visible;
    if (q.isNotEmpty) {
      visible = state.services;
    } else {
      visible = hasConcerns && _selectedCategory != null
          ? state.services.where((s) => s.category == _selectedCategory).toList()
          : (!hasConcerns ? state.services : <ServiceModel>[]);
    }

    if (q.isNotEmpty) {
      visible = visible.where((s) {
        final name = s.name.toLowerCase();
        final desc = s.description.toLowerCase();
        final cat = s.category.toLowerCase();
        return name.contains(q) || desc.contains(q) || cat.contains(q);
      }).toList(growable: false);
    }

    final selected = state.selectedServices;
    final showCollapsedSelection = selected.isNotEmpty && !_expanded && q.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selected.isNotEmpty) ...[
          _SelectedServicesPanel(
            services: selected,
            collapsed: showCollapsedSelection,
            onChange: () => setState(() => _expanded = true),
            onDone: () {
              FocusScope.of(context).unfocus();
              setState(() => _expanded = false);
            },
            onRemove: (s) => context.read<AppointmentCubit>().removeService(s),
            onClearAll: () => context.read<AppointmentCubit>().clearSelectedServices(),
          ),
          const SizedBox(height: 14),
        ],

        // ── Search ─────────────────────────────────────────────────────────
        if (!showCollapsedSelection) ...[
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.hairline, width: 1),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Icon(Icons.search_rounded,
                    color: AppColors.subText, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _onQueryChanged,
                    style: const TextStyle(color: AppColors.text, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'Search consultations / treatments',
                      hintStyle: TextStyle(color: AppColors.subText),
                      border: InputBorder.none,
                      isCollapsed: true,
                    ),
                  ),
                ),
                if (_query.trim().isNotEmpty)
                  GestureDetector(
                    onTap: () => setState(() {
                      _searchCtrl.clear();
                      _query = '';
                    }),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.hairline, width: 1),
                      ),
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.subText, size: 18),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // ── Concern chips ──────────────────────────────────────────────────
        if (!showCollapsedSelection && hasConcerns) ...[
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map(
                (c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ConcernChip(
                    label: c,
                    selected: _selectedCategory == c,
                    onTap: () => setState(() => _selectedCategory = c),
                  ),
                ),
              ).toList(),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // ── Hint when no chip selected yet ────────────────────────────────
        if (showCollapsedSelection)
          const SizedBox.shrink()
        else if (q.isEmpty && hasConcerns && _selectedCategory == null)
          const _HintCard(message: 'Select a concern above to see services.')
        else if (visible.isEmpty)
          const _HintCard(message: 'No matching consultations found.')
        else
          _FlatServiceList(
            services: visible,
            state: state,
            onSelected: _selectService,
          ),
      ],
    );
  }
}

// Horizontal filter chip
class _ConcernChip extends StatelessWidget {
  const _ConcernChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: AppColors.hairline,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.text : AppColors.subText,
          ),
        ),
      ),
    );
  }
}

// Flat list of service cards
class _FlatServiceList extends StatelessWidget {
  const _FlatServiceList({
    required this.services,
    required this.state,
    required this.onSelected,
  });
  final List<ServiceModel> services;
  final AppointmentState state;
  final ValueChanged<ServiceModel> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final s = services[i];
        final selected = state.selectedService?.id == s.id;
        return _ServiceCard(
          service: s,
          selected: selected,
          onTap: () => onSelected(s),
        );
      },
    );
  }
}

class _SelectedServicesPanel extends StatelessWidget {
  const _SelectedServicesPanel({
    required this.services,
    required this.collapsed,
    required this.onChange,
    required this.onDone,
    required this.onRemove,
    required this.onClearAll,
  });
  final List<ServiceModel> services;
  final bool collapsed;
  final VoidCallback onChange;
  final VoidCallback onDone;
  final ValueChanged<ServiceModel> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.hairline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.hairline, width: 1),
                ),
                child: const Icon(Icons.check_rounded,
                    color: AppColors.text, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected treatments',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.subText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${services.length} selected',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (collapsed)
                _PillAction(label: 'Change', onTap: onChange)
              else
                _PillAction(label: 'Done', onTap: onDone),
            ],
          ),
          if (!collapsed) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in services)
                  _SelectedChip(
                    label: s.name,
                    onRemove: () => onRemove(s),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: onClearAll,
              behavior: HitTestBehavior.opaque,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Clear all',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.subText,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SelectedChip extends StatelessWidget {
  const _SelectedChip({required this.label, required this.onRemove});
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.hairline, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                size: 16, color: AppColors.subText),
          ),
        ],
      ),
    );
  }
}

class _PillAction extends StatelessWidget {
  const _PillAction({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.hairline, width: 1),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.selected,
    required this.onTap,
  });
  final ServiceModel service;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceMuted : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.hairline,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: selected ? AppColors.tint : AppColors.surfaceMuted,
              child: Text(
                service.name.isNotEmpty ? service.name[0].toUpperCase() : 'S',
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (service.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      service.description,
                      style: const TextStyle(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (service.price != '0' && service.price.isNotEmpty)
                  Text(
                    '₹${service.price}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                if (service.duration > 0)
                  Text(
                    '${service.duration} min',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.subText,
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

// ── Doctors ───────────────────────────────────────────────────────────────────

class _DoctorsSection extends StatelessWidget {
  const _DoctorsSection({required this.state});
  final AppointmentState state;

  @override
  Widget build(BuildContext context) {
    if (state.loadingDoctors) return const _LoadingCard();

    final doctors = state.doctors.where((d) => d.isDoctor).toList();

    if (doctors.isEmpty) {
      return _EmptyCard(
        message: 'No doctors available.',
        onRetry: () {
          final auth = context.read<AuthCubit>().state;
          context
              .read<AppointmentCubit>()
              .loadDoctors(docexaUserMapId: auth.docexaUserMapId);
        },
      );
    }

    return Column(
      children: doctors.map((d) => _DoctorCard(
            doctor: d,
            selected: state.selectedDoctor?.id == d.id,
            onTap: () => context.read<AppointmentCubit>().selectDoctor(d),
          )).toList(),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.selected,
    required this.onTap,
  });
  final DoctorModel doctor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.roseSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.maroon : AppColors.border,
            width: selected ? 1.5 : 0.8,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.mauveLight,
              backgroundImage: doctor.imageUrl.isNotEmpty
                  ? NetworkImage(doctor.imageUrl)
                  : null,
              child: doctor.imageUrl.isEmpty
                  ? Text(
                      doctor.name.isNotEmpty
                          ? doctor.name[0].toUpperCase()
                          : 'D',
                      style: const TextStyle(
                        color: AppColors.maroon,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (doctor.specialization.isNotEmpty)
                    Text(
                      doctor.specialization,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.subText),
                    ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.maroon, size: 20),
          ],
        ),
      ),
    );
  }
}

// ── Rooms ─────────────────────────────────────────────────────────────────────

class _RoomsSection extends StatelessWidget {
  const _RoomsSection({required this.state});
  final AppointmentState state;

  @override
  Widget build(BuildContext context) {
    if (state.rooms.isEmpty) {
      return const _EmptyCard(message: 'No rooms available.', onRetry: null);
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: state.rooms.map((room) {
        final selected = state.selectedRoom?.id == room.id;
        return GestureDetector(
          onTap: () => context.read<AppointmentCubit>().selectRoom(room),
          child: _RoomChip(room: room, selected: selected),
        );
      }).toList(),
    );
  }
}

class _RoomChip extends StatelessWidget {
  const _RoomChip({required this.room, required this.selected});
  final RoomModel room;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.maroon : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppColors.maroon : AppColors.border,
          width: 0.8,
        ),
      ),
      child: Text(
        room.name,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.text,
        ),
      ),
    );
  }
}

// ── Date Picker ───────────────────────────────────────────────────────────────

class _DatePicker extends StatelessWidget {
  const _DatePicker({
    required this.selectedDate,
    required this.onDateSelected,
  });
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 14,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final date = DateTime.now().add(Duration(days: i));
          final selected = selectedDate.day == date.day &&
              selectedDate.month == date.month &&
              selectedDate.year == date.year;
          return GestureDetector(
            onTap: () => onDateSelected(date),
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
                      color:
                          selected ? Colors.white70 : AppColors.subText,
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
                      color: selected ? Colors.white70 : AppColors.subText,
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

  static String _weekday(int day) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[(day - 1).clamp(0, 6)];
  }

  static String _month(int m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[(m - 1).clamp(0, 11)];
  }
}

// ── Slots ─────────────────────────────────────────────────────────────────────

class _SlotsSection extends StatelessWidget {
  const _SlotsSection({required this.state});
  final AppointmentState state;

  @override
  Widget build(BuildContext context) {
    if (state.selectedDoctor == null || state.selectedRoom == null) {
      return _HintCard(
        message: state.selectedDoctor == null
            ? 'Select a doctor or therapist to see slots.'
            : 'Select a room to see slots.',
      );
    }
    if (state.loadingSlots) return const _LoadingCard();
    if (state.slots.isEmpty) {
      return _EmptyCard(
        message: 'No slots available for this date.',
        onRetry: () {
          final cubit = context.read<AppointmentCubit>();
          final s = cubit.state;
          final doc = s.selectedDoctor!;
          final estId = doc.establishmentId != 0
              ? doc.establishmentId
              : context.read<AuthCubit>().state.docexaUserMapId;
          cubit.loadSlots(
            establishmentId: estId,
            doctorId: doc.id,
            roomId: s.selectedRoom!.id,
            date: s.selectedDate,
          );
        },
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: state.slots.map((slot) {
        final selected = state.selectedSlot?.time == slot.time;
        final disabled = !slot.isAvailable;
        return GestureDetector(
          onTap: disabled
              ? null
              : () => context.read<AppointmentCubit>().selectSlot(slot),
          child: _SlotChip(slot: slot, selected: selected),
        );
      }).toList(),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({required this.slot, required this.selected});
  final SlotModel slot;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isBooked = slot.isBooked;
    final isOccupied = slot.isOccupied;
    final disabled = !slot.isAvailable;

    Color bg;
    Color borderColor;
    Color textColor;

    if (selected) {
      bg = AppColors.maroon;
      borderColor = AppColors.maroon;
      textColor = Colors.white;
    } else if (isBooked) {
      bg = AppColors.mauveLight;
      borderColor = AppColors.border;
      textColor = AppColors.subText;
    } else if (isOccupied) {
      bg = const Color(0xFFF5DCDC);
      borderColor = AppColors.mediumRose;
      textColor = AppColors.subText;
    } else {
      bg = AppColors.surface;
      borderColor = AppColors.border;
      textColor = AppColors.text;
    }

    return Opacity(
      opacity: disabled ? 0.5 : 1.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 0.8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              slot.time,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (isBooked)
              Text(
                'Booked',
                style: TextStyle(fontSize: 10, color: textColor),
              )
            else if (isOccupied)
              Text(
                'Occupied',
                style: TextStyle(fontSize: 10, color: textColor),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.subText, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.subText, fontSize: 13),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onRetry,
              child: const Text(
                'Retry',
                style: TextStyle(
                  color: AppColors.maroon,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HintCard extends StatelessWidget {
  const _HintCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.mauveLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.8),
      ),
      child: Row(
        children: [
          const Icon(Icons.touch_app_outlined,
              color: AppColors.maroon, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.maroon,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
