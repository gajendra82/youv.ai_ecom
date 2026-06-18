enum SlotStatus { available, booked, occupied }

class SlotModel {
  SlotModel({
    required this.time,
    required this.status,
    this.slotId = '',
    this.startTime = '',
    this.endTime = '',
  });

  final String time;
  final SlotStatus status;
  final String slotId;
  final String startTime;
  final String endTime;

  bool get isAvailable => status == SlotStatus.available;
  bool get isBooked => status == SlotStatus.booked;
  bool get isOccupied => status == SlotStatus.occupied;

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    final rawStatus =
        (json['tag'] as String? ?? json['status'] as String? ?? '')
            .toLowerCase();
    SlotStatus slotStatus;
    if (json['is_booked'] == true || rawStatus == 'booked') {
      slotStatus = SlotStatus.booked;
    } else if (json['is_occupied'] == true || rawStatus == 'occupied') {
      slotStatus = SlotStatus.occupied;
    } else {
      slotStatus = SlotStatus.available;
    }

    final time = json['slot'] as String? ??
        json['time'] as String? ??
        json['slot_time'] as String? ??
        json['start_time'] as String? ??
        '';

    return SlotModel(
      time: time,
      status: slotStatus,
      slotId: json['id']?.toString() ?? json['slot_id']?.toString() ?? '',
      startTime: json['start_time'] as String? ?? time,
      endTime: json['end'] as String? ?? json['end_time'] as String? ?? '',
    );
  }
}
