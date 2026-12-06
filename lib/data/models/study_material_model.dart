import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/study_material_entity.dart';

class StudyMaterialModel extends StudyMaterialEntity {
  const StudyMaterialModel({
    required super.id,
    required super.schoolId,
    required super.classId,
    required super.sectionId,
    required super.subjectId,
    required super.title,
    required super.uploadedBy,
    required super.uploadedAt,
    required super.type,
    super.description,
    super.resourceUrl,
    super.metadata = const {},
  });

  factory StudyMaterialModel.fromEntity(StudyMaterialEntity entity) {
    return StudyMaterialModel(
      id: entity.id,
      schoolId: entity.schoolId,
      classId: entity.classId,
      sectionId: entity.sectionId,
      subjectId: entity.subjectId,
      title: entity.title,
      description: entity.description,
      resourceUrl: entity.resourceUrl,
      type: entity.type,
      uploadedBy: entity.uploadedBy,
      uploadedAt: entity.uploadedAt,
      metadata: entity.metadata,
    );
  }

  factory StudyMaterialModel.fromJson(Map<String, dynamic> json) {
    return StudyMaterialModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      sectionId: json['sectionId'] as String? ?? '',
      subjectId: json['subjectId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      resourceUrl: json['resourceUrl'] as String?,
      type:
          StudyMaterialType.fromString(json['type'] as String?) ??
          StudyMaterialType.other,
      uploadedBy: json['uploadedBy'] as String? ?? '',
      uploadedAt:
          ModelSerialization.parseDateTime(json['uploadedAt']) ??
          DateTime.now(),
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory StudyMaterialModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return StudyMaterialModel.fromJson({...data, 'id': doc.id});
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
      'resourceUrl': resourceUrl,
      'type': type.name,
      'uploadedBy': uploadedBy,
      'uploadedAt': uploadedAt.toIso8601String(),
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
      'resourceUrl': resourceUrl,
      'type': type.name,
      'uploadedBy': uploadedBy,
      'uploadedAt': ModelSerialization.toFirestoreDateTime(uploadedAt),
      'metadata': metadata,
    };
  }

  StudyMaterialEntity toEntity() => this;
}
