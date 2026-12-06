import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/online_class_entity.dart';

class OnlineClassModel extends OnlineClassEntity {
  const OnlineClassModel({
    required super.id,
    required super.schoolId,
    required super.classId,
    required super.sectionId,
    required super.subjectId,
    required super.title,
    required super.meetingUrl,
    required super.scheduledAt,
    required super.durationMinutes,
    required super.hostedBy,
    required super.status,
    super.metadata = const {},
  });

  factory OnlineClassModel.fromEntity(OnlineClassEntity entity) {
    return OnlineClassModel(
      id: entity.id,
      schoolId: entity.schoolId,
      classId: entity.classId,
      sectionId: entity.sectionId,
      subjectId: entity.subjectId,
      title: entity.title,
      meetingUrl: entity.meetingUrl,
      scheduledAt: entity.scheduledAt,
      durationMinutes: entity.durationMinutes,
      hostedBy: entity.hostedBy,
      status: entity.status,
      metadata: entity.metadata,
    );
  }

  factory OnlineClassModel.fromJson(Map<String, dynamic> json) {
    return OnlineClassModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      sectionId: json['sectionId'] as String? ?? '',
      subjectId: json['subjectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      meetingUrl: json['meetingUrl'] as String? ?? '',
      scheduledAt:
          ModelSerialization.parseDateTime(json['scheduledAt']) ??
          DateTime.now(),
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 30,
      hostedBy: json['hostedBy'] as String? ?? '',
      status:
          OnlineClassStatus.fromString(json['status'] as String?) ??
          OnlineClassStatus.scheduled,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory OnlineClassModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return OnlineClassModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'schoolId': schoolId,
      'classId': classId,
      'sectionId': sectionId,
      'subjectId': subjectId,
      'title': title,
      'meetingUrl': meetingUrl,
      'scheduledAt': scheduledAt.toIso8601String(),
      'durationMinutes': durationMinutes,
      'hostedBy': hostedBy,
      'status': status.name,
      'metadata': metadata,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'classId': classId,
      'sectionId': sectionId,
      'subjectId': subjectId,
      'title': title,
      'meetingUrl': meetingUrl,
      'scheduledAt': ModelSerialization.toFirestoreDateTime(scheduledAt),
      'durationMinutes': durationMinutes,
      'hostedBy': hostedBy,
      'status': status.name,
      'metadata': metadata,
    };
  }

  OnlineClassEntity toEntity() => this;
}
