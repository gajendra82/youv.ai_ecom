import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../model/doctor_model.dart';
import '../../model/patient_appointment_model.dart';
import '../../model/room_model.dart';
import '../../model/service_model.dart';
import '../../model/slot_model.dart';
import '../../model/services/appointment_api.dart';
import '../../model/services/doctor_api.dart';
import '../../model/services/service_api.dart';
import '../../model/services/slot_api.dart';

class AppointmentCubit extends Cubit<AppointmentState> {
  AppointmentCubit({required ApiClient apiClient})
      : _serviceApi = ServiceApi(apiClient),
        _doctorApi = DoctorApi(apiClient),
        _slotApi = SlotApi(apiClient),
        _appointmentApi = AppointmentApi(apiClient),
        super(AppointmentState.initial());

  final ServiceApi _serviceApi;
  final DoctorApi _doctorApi;
  final SlotApi _slotApi;
  final AppointmentApi _appointmentApi;

  // ── Services ──────────────────────────────────────────────────────────────

  Future<void> loadServices({
    required String patientId,
    required int docexaUserMapId,
  }) async {
    emit(state.copyWith(loadingServices: true, errorMessage: null));
    try {
      final services = await _serviceApi.getServices(
        patientId: patientId,
        docexaUserMapId: docexaUserMapId,
      );
      emit(state.copyWith(
        services: services,
        loadingServices: false,
        patientId: patientId,
        docexaUserMapId: docexaUserMapId,
      ));
    } catch (e) {
      emit(state.copyWith(
        loadingServices: false,
        errorMessage: 'Could not load services. Check your connection.',
      ));
    }
  }

  void selectService(ServiceModel service) {
    final current = state.selectedServices;
    final exists = current.any((s) => s.id == service.id);

    final next = exists
        ? current.where((s) => s.id != service.id).toList(growable: false)
        : <ServiceModel>[...current, service];

    emit(state.copyWith(
      selectedServices: next,
      // Keep selectedService as the "primary" for API compatibility.
      selectedService: next.isEmpty ? null : next.first,
      slots: const [],
      clearSelectedDoctor: true,
      clearSelectedSlot: true,
      clearError: true,
    ));
  }

  void removeService(ServiceModel service) {
    final next =
        state.selectedServices.where((s) => s.id != service.id).toList(growable: false);
    emit(state.copyWith(
      selectedServices: next,
      selectedService: next.isEmpty ? null : next.first,
      clearError: true,
    ));
  }

  void clearSelectedServices() {
    emit(state.copyWith(
      selectedServices: const [],
      clearSelectedService: true,
      clearError: true,
    ));
  }

  // ── Doctors ───────────────────────────────────────────────────────────────

  Future<void> loadDoctors({required int docexaUserMapId}) async {
    emit(state.copyWith(loadingDoctors: true, errorMessage: null));
    try {
      final doctors = await _doctorApi.getStaff(docexaUserMapId: docexaUserMapId);
      emit(state.copyWith(doctors: doctors, loadingDoctors: false));
    } catch (e) {
      emit(state.copyWith(
        loadingDoctors: false,
        errorMessage: 'Could not load staff. Check your connection.',
      ));
    }
  }

  void selectDoctor(DoctorModel doctor) {
    emit(state.copyWith(
      selectedDoctor: doctor,
      slots: const [],
      clearSelectedSlot: true,
      clearError: true,
    ));
    // Auto-load slots using new available-slots API.
    final svc = state.selectedService ?? (state.selectedServices.isNotEmpty ? state.selectedServices.first : null);
    if (svc == null) return;
    loadSlots(
      patientId: int.tryParse(state.patientId) ?? 0,
      docexaUserMapId: state.docexaUserMapId,
      clinicId: doctor.establishmentId != 0 ? doctor.establishmentId : state.docexaUserMapId,
      serviceId: svc.id,
      doctorId: doctor.id,
      date: state.selectedDate,
    );
  }

  // ── Rooms ─────────────────────────────────────────────────────────────────

  void loadRooms() {
    // TODO: Replace with real room API when available
    final rooms = RoomModel.placeholders();
    emit(state.copyWith(
      rooms: rooms,
      selectedRoom: rooms.isEmpty ? null : rooms.first,
    ));
  }

  void selectRoom(RoomModel room) {
    emit(state.copyWith(
      selectedRoom: room,
      slots: const [],
      clearSelectedSlot: true,
      clearError: true,
    ));
    // Room selection is no longer part of the booking UX.
  }

  // ── Slots ─────────────────────────────────────────────────────────────────

  Future<void> loadSlots({
    required int patientId,
    required int docexaUserMapId,
    required int clinicId,
    required int serviceId,
    required int doctorId,
    required DateTime date,
  }) async {
    emit(state.copyWith(loadingSlots: true, errorMessage: null));
    try {
      final slots = await _slotApi.getSlots(
        patientId: patientId,
        docexaUserMapId: docexaUserMapId,
        clinicId: clinicId,
        serviceId: serviceId,
        doctorId: doctorId,
        date: date,
      );
      emit(state.copyWith(slots: slots, loadingSlots: false));
    } catch (e) {
      emit(state.copyWith(
        loadingSlots: false,
        errorMessage: 'Could not load time slots. Check your connection.',
      ));
    }
  }

  void selectSlot(SlotModel slot) {
    emit(state.copyWith(selectedSlot: slot, errorMessage: null));
  }

  // ── Date ──────────────────────────────────────────────────────────────────

  void selectDate(DateTime date) {
    emit(state.copyWith(
      selectedDate: date,
      slots: const [],
      clearSelectedSlot: true,
      clearError: true,
    ));
    // Auto-reload slots when doctor + service are selected.
    final doc = state.selectedDoctor;
    final svc = state.selectedService ?? (state.selectedServices.isNotEmpty ? state.selectedServices.first : null);
    if (doc == null || svc == null) return;
    loadSlots(
      patientId: int.tryParse(state.patientId) ?? 0,
      docexaUserMapId: state.docexaUserMapId,
      clinicId: doc.establishmentId != 0 ? doc.establishmentId : state.docexaUserMapId,
      serviceId: svc.id,
      doctorId: doc.id,
      date: date,
    );
  }

  // ── Patient appointments ──────────────────────────────────────────────────

  Future<void> loadPatientAppointments({
    required String patientId,
    int page = 1,
    String reason = 'manual',
  }) async {
    if (patientId.isEmpty) {
      debugPrint(
        '[AppointmentsCubit] skip load ($reason): empty patientId',
      );
      return;
    }

    debugPrint(
      '[AppointmentsCubit] load start ($reason) patientId=$patientId page=$page',
    );

    emit(state.copyWith(loadingAppointments: true, appointmentsError: null));
    try {
      final result = await _appointmentApi.getPatientAppointments(
        patientId: patientId,
        page: page,
      );
      debugPrint(
        '[AppointmentsCubit] load success ($reason): '
        '${result.appointments.length} appointment(s)',
      );
      emit(state.copyWith(
        patientAppointments: result.appointments,
        loadingAppointments: false,
        patientId: patientId,
      ));
    } catch (e) {
      debugPrint('[AppointmentsCubit] load failed ($reason): $e');
      emit(state.copyWith(
        loadingAppointments: false,
        appointmentsError: 'Could not load appointments. Check your connection.',
      ));
    }
  }

  void clearPatientAppointments() {
    debugPrint('[AppointmentsCubit] clearing cached appointments');
    emit(state.copyWith(
      patientAppointments: const [],
      loadingAppointments: false,
      appointmentsError: null,
      clearAppointmentsError: true,
    ));
  }

  // ── Book ──────────────────────────────────────────────────────────────────

  Future<void> bookAppointment({
    required String patientId,
    required int docexaUserMapId,
  }) async {
    final doc = state.selectedDoctor;
    final slot = state.selectedSlot;
    final room = state.selectedRoom;

    if (state.selectedServices.isEmpty ||
        doc == null ||
        slot == null ||
        room == null) {
      emit(state.copyWith(errorMessage: 'Please complete all selections'));
      return;
    }

    emit(state.copyWith(booking: true, errorMessage: null));

    final dateStr = _formatDate(state.selectedDate);

    final error = await _appointmentApi.createAppointment(
      patientId: patientId,
      docexaUserMapId: docexaUserMapId,
      serviceIds: state.selectedServices.map((service) => service.id).toList(),
      doctorId: doc.id,
      roomId: room.id,
      slotTime: slot.time,
      date: dateStr,
      notes: state.selectedServices.length > 1
          ? 'Additional treatments: ${state.selectedServices.skip(1).map((s) => s.name).join(', ')}'
          : null,
    );

    if (error != null) {
      emit(state.copyWith(booking: false, errorMessage: error));
    } else {
      await loadPatientAppointments(
        patientId: patientId,
        reason: 'booking-success',
      );
      emit(state.copyWith(booking: false, booked: true));
    }
  }

  void resetBookedFlag() => emit(state.copyWith(booked: false));

  void clearError() => emit(state.copyWith(errorMessage: null));

  static String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

// ── State ─────────────────────────────────────────────────────────────────────

class AppointmentState extends Equatable {
  const AppointmentState({
    required this.services,
    required this.doctors,
    required this.slots,
    required this.rooms,
    required this.selectedServices,
    required this.selectedDate,
    required this.loadingServices,
    required this.loadingDoctors,
    required this.loadingSlots,
    required this.loadingAppointments,
    required this.booking,
    required this.booked,
    this.patientAppointments = const [],
    this.patientId = '',
    this.selectedService,
    this.selectedDoctor,
    this.selectedSlot,
    this.selectedRoom,
    this.errorMessage,
    this.appointmentsError,
    this.docexaUserMapId = 0,
  });

  factory AppointmentState.initial() => AppointmentState(
        services: const [],
        doctors: const [],
        slots: const [],
        rooms: const [],
        selectedServices: const [],
        selectedDate: DateTime.now(),
        loadingServices: false,
        loadingDoctors: false,
        loadingSlots: false,
        loadingAppointments: false,
        booking: false,
        booked: false,
      );

  final List<ServiceModel> services;
  final List<DoctorModel> doctors;
  final List<SlotModel> slots;
  final List<RoomModel> rooms;
  final List<ServiceModel> selectedServices;
  final String patientId;
  final ServiceModel? selectedService;
  final DoctorModel? selectedDoctor;
  final SlotModel? selectedSlot;
  final RoomModel? selectedRoom;
  final DateTime selectedDate;
  final bool loadingServices;
  final bool loadingDoctors;
  final bool loadingSlots;
  final bool loadingAppointments;
  final bool booking;
  final bool booked;
  final List<PatientAppointmentModel> patientAppointments;
  final String? errorMessage;
  final String? appointmentsError;
  final int docexaUserMapId;

  bool get canBook =>
      selectedServices.isNotEmpty &&
      selectedDoctor != null &&
      selectedSlot != null &&
      selectedRoom != null;

  AppointmentState copyWith({
    List<ServiceModel>? services,
    List<DoctorModel>? doctors,
    List<SlotModel>? slots,
    List<RoomModel>? rooms,
    List<ServiceModel>? selectedServices,
    String? patientId,
    ServiceModel? selectedService,
    DoctorModel? selectedDoctor,
    SlotModel? selectedSlot,
    RoomModel? selectedRoom,
    DateTime? selectedDate,
    bool? loadingServices,
    bool? loadingDoctors,
    bool? loadingSlots,
    bool? loadingAppointments,
    bool? booking,
    bool? booked,
    List<PatientAppointmentModel>? patientAppointments,
    String? errorMessage,
    String? appointmentsError,
    int? docexaUserMapId,
    bool clearAppointmentsError = false,
    bool clearSelectedService = false,
    bool clearSelectedDoctor = false,
    bool clearSelectedSlot = false,
    bool clearSelectedRoom = false,
    bool clearError = false,
  }) {
    return AppointmentState(
      services: services ?? this.services,
      doctors: doctors ?? this.doctors,
      slots: slots ?? this.slots,
      rooms: rooms ?? this.rooms,
      selectedServices: selectedServices ?? this.selectedServices,
      patientId: patientId ?? this.patientId,
      selectedService: clearSelectedService ? null : (selectedService ?? this.selectedService),
      selectedDoctor: clearSelectedDoctor ? null : (selectedDoctor ?? this.selectedDoctor),
      selectedSlot: clearSelectedSlot ? null : (selectedSlot ?? this.selectedSlot),
      selectedRoom: clearSelectedRoom ? null : (selectedRoom ?? this.selectedRoom),
      selectedDate: selectedDate ?? this.selectedDate,
      loadingServices: loadingServices ?? this.loadingServices,
      loadingDoctors: loadingDoctors ?? this.loadingDoctors,
      loadingSlots: loadingSlots ?? this.loadingSlots,
      loadingAppointments: loadingAppointments ?? this.loadingAppointments,
      booking: booking ?? this.booking,
      booked: booked ?? this.booked,
      patientAppointments: patientAppointments ?? this.patientAppointments,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      appointmentsError:
          clearAppointmentsError ? null : (appointmentsError ?? this.appointmentsError),
      docexaUserMapId: docexaUserMapId ?? this.docexaUserMapId,
    );
  }

  @override
  List<Object?> get props => [
        services, doctors, slots, rooms,
        selectedServices,
        patientId,
        selectedService, selectedDoctor, selectedSlot, selectedRoom,
        selectedDate, loadingServices, loadingDoctors, loadingSlots,
        loadingAppointments, patientAppointments,
        booking, booked, errorMessage, appointmentsError, docexaUserMapId,
      ];
}
