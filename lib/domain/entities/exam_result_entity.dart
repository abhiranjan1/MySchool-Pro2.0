/// A single subject's marks for one student in one exam.
class ExamResultEntity {
  const ExamResultEntity({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.schoolId,
    required this.subject,
    required this.marksObtained,
    required this.totalMarks,
    this.grade,
    this.remarks,
    this.publishedAt,
  });

  final String id;
  final String examId;
  final String studentId;
  final String schoolId;
  final String subject;
  final double marksObtained;
  final double totalMarks;

  /// Letter grade (e.g. 'A+'), computed server-side or by a teacher.
  final String? grade;
  final String? remarks;
  final DateTime? publishedAt;

  double get percentage =>
      totalMarks <= 0 ? 0 : (marksObtained / totalMarks) * 100;

  bool get isPass => marksObtained >= (totalMarks * 0.35);

  ExamResultEntity copyWith({
    String? id,
    String? examId,
    String? studentId,
    String? schoolId,
    String? subject,
    double? marksObtained,
    double? totalMarks,
    String? grade,
    String? remarks,
    DateTime? publishedAt,
  }) {
    return ExamResultEntity(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      studentId: studentId ?? this.studentId,
      schoolId: schoolId ?? this.schoolId,
      subject: subject ?? this.subject,
      marksObtained: marksObtained ?? this.marksObtained,
      totalMarks: totalMarks ?? this.totalMarks,
      grade: grade ?? this.grade,
      remarks: remarks ?? this.remarks,
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }
}
