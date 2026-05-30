class RoomModel {
  RoomModel({required this.id, required this.name});

  final int id;
  final String name;

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: json['name'] as String? ?? json['room_name'] as String? ?? 'Room ${json['id']}',
    );
  }

  // TODO: Replace with real room API when available
  static List<RoomModel> placeholders() => [
        RoomModel(id: 1, name: 'Room 1'),
        RoomModel(id: 2, name: 'Room 2'),
        RoomModel(id: 3, name: 'Room 3'),
      ];
}
