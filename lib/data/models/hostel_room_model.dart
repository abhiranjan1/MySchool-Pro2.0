import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/hostel_room_entity.dart';

class HostelRoomModel extends HostelRoomEntity {
  const HostelRoomModel({
    required super.id,
    required super.schoolId,
    required super.block,
    required super.roomNumber,
    required super.capacity,
    required super.gender,
    super.occupantIds = const [],
    super.metadata = const {},
  });

  factory HostelRoomModel.fromEntity(HostelRoomEntity entity) {
    return HostelRoomModel(
      id: entity.id,
      schoolId: entity.schoolId,
      block: entity.block,
      roomNumber: entity.roomNumber,
      capacity: entity.capacity,
      gender: entity.gender,
      occupantIds: entity.occupantIds,
      metadata: entity.metadata,
    );
  }

  factory HostelRoomModel.fromJson(Map<String, dynamic> json) {
    return HostelRoomModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      block: json['block'] as String? ?? '',
      roomNumber: json['roomNumber'] as String? ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 0,
      gender: json['gender'] as String? ?? 'Boys',
      occupantIds: ModelSerialization.parseStringList(json['occupantIds']),
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory HostelRoomModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return HostelRoomModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'block': block,
      'roomNumber': roomNumber,
      'capacity': capacity,
      'gender': gender,
      'occupantIds': occupantIds,
      'metadata': metadata,
    };
  }
}
