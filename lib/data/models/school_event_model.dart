import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/school_event_entity.dart';

class SchoolEventModel extends SchoolEventEntity {
  const SchoolEventModel({
    required super.id,
    required super.schoolId,
    required super.title,
    required super.startAt,
    required super.endAt,
    required super.type,
    super.description,
    super.location,
    super.registrationCount = 0,
    super.metadata = const {},
  });

  factory SchoolEventModel.fromEntity(SchoolEventEntity entity) {
    return SchoolEventModel(
      id: entity.id,
      schoolId: entity.schoolId,
      title: entity.title,
      description: entity.description,
      location: entity.location,
      startAt: entity.startAt,
      endAt: entity.endAt,
      type: entity.type,
      registrationCount: entity.registrationCount,
      metadata: entity.metadata,
    );
  }

  factory SchoolEventModel.fromJson(Map<String, dynamic> json) {
    return SchoolEventModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      location: json['location'] as String?,
      startAt: ModelSerialization.parseDateTime(json['startAt']) ??
          DateTime.now(),
      endAt: ModelSerialization.parseDateTime(json['endAt']) ??
          DateTime.now(),
      type: json['type'] as String? ?? 'event',
      registrationCount: (json['registrationCount'] as num?)?.toInt() ?? 0,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory SchoolEventModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return SchoolEventModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'title': title,
      'description': description,
      'location': location,
      'startAt': ModelSerialization.toFirestoreDateTime(startAt),
      'endAt': ModelSerialization.toFirestoreDateTime(endAt),
      'type': type,
      'registrationCount': registrationCount,
      'metadata': metadata,
    };
  }
}
