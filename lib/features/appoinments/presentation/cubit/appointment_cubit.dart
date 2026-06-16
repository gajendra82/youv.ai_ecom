import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../model/doctor_model.dart';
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
      emit(state.copyWith(services: services, loadingServices: false));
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
  }

  // ── Rooms ─────────────────────────────────────────────────────────────────

  void loadRooms() {
    // TODO: Replace with real room API when available
    emit(state.copyWith(rooms: RoomModel.placeholders()));
  }

  void selectRoom(RoomModel room) {
    emit(state.copyWith(
      selectedRoom: room,
      slots: const [],
      clearSelectedSlot: true,
      clearError: true,
    ));
    // Auto-load slots if doctor + date are already selected
    if (state.selectedDoctor != null) {
      loadSlots(
        establishmentId: state.selectedDoctor!.establishmentId != 0
            ? state.selectedDoctor!.establishmentId
            : state.docexaUserMapId,
        doctorId: state.selectedDoctor!.id,
        roomId: room.id,
        date: state.selectedDate,
      );
    }
  }

  // ── Slots ─────────────────────────────────────────────────────────────────

  Future<void> loadSlots({
    required int establishmentId,
    required int doctorId,
    required int roomId,
    required DateTime date,
  }) async {
    emit(state.copyWith(loadingSlots: true, errorMessage: null));
    try {
      final slots = await _slotApi.getSlots(
        establishmentId: establishmentId,
        doctorId: doctorId,
        roomId: roomId,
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
    // Auto-reload slots if doctor + room are already selected
    if (state.selectedDoctor != null && state.selectedRoom != null) {
      final estId = state.selectedDoctor!.establishmentId != 0
          ? state.selectedDoctor!.establishmentId
          : state.docexaUserMapId;
      loadSlots(
        establishmentId: estId,
        doctorId: state.selectedDoctor!.id,
        roomId: state.selectedRoom!.id,
        date: date,
      );
    }
  }

  // ── Book ──────────────────────────────────────────────────────────────────

  Future<void> bookAppointment({
    required String patientId,
    required int docexaUserMapId,
  }) async {
    final svc = state.selectedService;
    final doc = state.selectedDoctor;
    final slot = state.selectedSlot;
    final room = state.selectedRoom;

    if (svc == null || doc == null || slot == null || room == null) {
      emit(state.copyWith(errorMessage: 'Please complete all selections'));
      return;
    }

    emit(state.copyWith(booking: true, errorMessage: null));

    final dateStr = _formatDate(state.selectedDate);

    final error = await _appointmentApi.createAppointment(
      patientId: patientId,
      docexaUserMapId: docexaUserMapId,
      serviceId: svc.id,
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
    required this.booking,
    required this.booked,
    this.selectedService,
    this.selectedDoctor,
    this.selectedSlot,
    this.selectedRoom,
    this.errorMessage,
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
        booking: false,
        booked: false,
      );

  final List<ServiceModel> services;
  final List<DoctorModel> doctors;
  final List<SlotModel> slots;
  final List<RoomModel> rooms;
  final List<ServiceModel> selectedServices;
  final ServiceModel? selectedService;
  final DoctorModel? selectedDoctor;
  final SlotModel? selectedSlot;
  final RoomModel? selectedRoom;
  final DateTime selectedDate;
  final bool loadingServices;
  final bool loadingDoctors;
  final bool loadingSlots;
  final bool booking;
  final bool booked;
  final String? errorMessage;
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
    ServiceModel? selectedService,
    DoctorModel? selectedDoctor,
    SlotModel? selectedSlot,
    RoomModel? selectedRoom,
    DateTime? selectedDate,
    bool? loadingServices,
    bool? loadingDoctors,
    bool? loadingSlots,
    bool? booking,
    bool? booked,
    String? errorMessage,
    int? docexaUserMapId,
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
      selectedService: clearSelectedService ? null : (selectedService ?? this.selectedService),
      selectedDoctor: clearSelectedDoctor ? null : (selectedDoctor ?? this.selectedDoctor),
      selectedSlot: clearSelectedSlot ? null : (selectedSlot ?? this.selectedSlot),
      selectedRoom: clearSelectedRoom ? null : (selectedRoom ?? this.selectedRoom),
      selectedDate: selectedDate ?? this.selectedDate,
      loadingServices: loadingServices ?? this.loadingServices,
      loadingDoctors: loadingDoctors ?? this.loadingDoctors,
      loadingSlots: loadingSlots ?? this.loadingSlots,
      booking: booking ?? this.booking,
      booked: booked ?? this.booked,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      docexaUserMapId: docexaUserMapId ?? this.docexaUserMapId,
    );
  }

  @override
  List<Object?> get props => [
        services, doctors, slots, rooms,
        selectedServices,
        selectedService, selectedDoctor, selectedSlot, selectedRoom,
        selectedDate, loadingServices, loadingDoctors, loadingSlots,
        booking, booked, errorMessage, docexaUserMapId,
      ];
}
