/// A hostel room with its current occupants.
class HostelRoomEntity {
  const HostelRoomEntity({
    required this.id,
    required this.schoolId,
    required this.block,
    required this.roomNumber,
    required this.capacity,
    required this.gender,
    this.occupantIds = const [],
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String block;
  final String roomNumber;
  final int capacity;
  final String gender; // Boys, Girls
  final List<String> occupantIds;
  final Map<String, dynamic> metadata;

  int get occupied => occupantIds.length;

  bool get isFull => occupied >= capacity;

  String get label => 'Block $block · Room $roomNumber';

  HostelRoomEntity copyWith({
    String? id,
    String? schoolId,
    String? block,
    String? roomNumber,
    int? capacity,
    String? gender,
    List<String>? occupantIds,
    Map<String, dynamic>? metadata,
  }) {
    return HostelRoomEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      block: block ?? this.block,
      roomNumber: roomNumber ?? this.roomNumber,
      capacity: capacity ?? this.capacity,
      gender: gender ?? this.gender,
      occupantIds: occupantIds ?? this.occupantIds,
      metadata: metadata ?? this.metadata,
    );
  }
}
