import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/timetable_entry_entity.dart';

class TimetableEntryModel extends TimetableEntryEntity {
  const TimetableEntryModel({
    required super.id,
    required super.schoolId,
    required super.classId,
    required super.sectionId,
    required super.day,
    required super.period,
    required super.subject,
    super.teacherId,
    super.metadata = const {},
  });

  factory TimetableEntryModel.fromEntity(TimetableEntryEntity entity) {
    return TimetableEntryModel(
      id: entity.id,
      schoolId: entity.schoolId,
      classId: entity.classId,
      sectionId: entity.sectionId,
      day: entity.day,
      period: entity.period,
      subject: entity.subject,
      teacherId: entity.teacherId,
      metadata: entity.metadata,
    );
  }

  factory TimetableEntryModel.fromJson(Map<String, dynamic> json) {
    return TimetableEntryModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      sectionId: json['sectionId'] as String? ?? '',
      day: (json['day'] as num?)?.toInt() ?? 0,
      period: (json['period'] as num?)?.toInt() ?? 1,
      subject: json['subject'] as String? ?? '',
      teacherId: json['teacherId'] as String?,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory TimetableEntryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return TimetableEntryModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'classId': classId,
      'sectionId': sectionId,
      'day': day,
      'period': period,
      'subject': subject,
      'teacherId': teacherId,
      'metadata': metadata,
    };
  }
}
