import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/certificate_entity.dart';

class CertificateModel extends CertificateEntity {
  const CertificateModel({
    required super.id,
    required super.schoolId,
    required super.studentId,
    required super.studentName,
    required super.type,
    required super.generatedAt,
    required super.generatedBy,
    super.metadata = const {},
  });

  factory CertificateModel.fromEntity(CertificateEntity entity) {
    return CertificateModel(
      id: entity.id,
      schoolId: entity.schoolId,
      studentId: entity.studentId,
      studentName: entity.studentName,
      type: entity.type,
      generatedAt: entity.generatedAt,
      generatedBy: entity.generatedBy,
      metadata: entity.metadata,
    );
  }

  factory CertificateModel.fromJson(Map<String, dynamic> json) {
    return CertificateModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      studentName: json['studentName'] as String? ?? '',
      type: json['type'] as String? ?? '',
      generatedAt:
          ModelSerialization.parseDateTime(json['generatedAt']) ??
          DateTime.now(),
      generatedBy: json['generatedBy'] as String? ?? '',
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory CertificateModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return CertificateModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'studentId': studentId,
      'studentName': studentName,
      'type': type,
      'generatedAt': ModelSerialization.toFirestoreDateTime(generatedAt),
      'generatedBy': generatedBy,
      'metadata': metadata,
    };
  }
}
