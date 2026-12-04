/// Record of a generated student certificate/document.
class CertificateEntity {
  const CertificateEntity({
    required this.id,
    required this.schoolId,
    required this.studentId,
    required this.studentName,
    required this.type,
    required this.generatedAt,
    required this.generatedBy,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String studentId;
  final String studentName;
  final String type;
  final DateTime generatedAt;
  final String generatedBy;
  final Map<String, dynamic> metadata;

  CertificateEntity copyWith({
    String? id,
    String? schoolId,
    String? studentId,
    String? studentName,
    String? type,
    DateTime? generatedAt,
    String? generatedBy,
    Map<String, dynamic>? metadata,
  }) {
    return CertificateEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      type: type ?? this.type,
      generatedAt: generatedAt ?? this.generatedAt,
      generatedBy: generatedBy ?? this.generatedBy,
      metadata: metadata ?? this.metadata,
    );
  }
}
