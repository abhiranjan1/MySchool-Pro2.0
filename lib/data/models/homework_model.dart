import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';

class HomeworkModel extends HomeworkEntity {
  const HomeworkModel({
    required super.id,
    required super.schoolId,
    required super.classId,
    required super.sectionId,
    required super.subjectId,
    required super.title,
    required super.assignedBy,
    required super.assignedAt,
    required super.dueDate,
    required super.status,
    super.description,
    super.attachments = const [],
    super.metadata = const {},
  });

  factory HomeworkModel.fromEntity(HomeworkEntity entity) {
    return HomeworkModel(
      id: entity.id,
      schoolId: entity.schoolId,
      classId: entity.classId,
      sectionId: entity.sectionId,
      subjectId: entity.subjectId,
      title: entity.title,
      description: entity.description,
      assignedBy: entity.assignedBy,
      assignedAt: entity.assignedAt,
      dueDate: entity.dueDate,
      attachments: entity.attachments,
      status: entity.status,
      metadata: entity.metadata,
    );
  }

  factory HomeworkModel.fromJson(Map<String, dynamic> json) {
    return HomeworkModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      sectionId: json['sectionId'] as String? ?? '',
      subjectId: json['subjectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      assignedBy: json['assignedBy'] as String? ?? '',
      assignedAt:
          ModelSerialization.parseDateTime(json['assignedAt']) ??
          DateTime.now(),
      dueDate:
          ModelSerialization.parseDateTime(json['dueDate']) ?? DateTime.now(),
      attachments: ModelSerialization.parseStringList(json['attachments']),
      status:
          HomeworkStatus.fromString(json['status'] as String?) ??
          HomeworkStatus.active,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory HomeworkModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return HomeworkModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'schoolId': schoolId,
      'classId': classId,
      'sectionId': sectionId,
      'subjectId': subjectId,
      'title': title,
      'description': description,
      'assignedBy': assignedBy,
      'assignedAt': assignedAt.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'attachments': attachments,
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
      'description': description,
      'assignedBy': assignedBy,
      'assignedAt': ModelSerialization.toFirestoreDateTime(assignedAt),
      'dueDate': ModelSerialization.toFirestoreDateTime(dueDate),
      'attachments': attachments,
      'status': status.name,
      'metadata': metadata,
    };
  }

  HomeworkEntity toEntity() => this;
}
