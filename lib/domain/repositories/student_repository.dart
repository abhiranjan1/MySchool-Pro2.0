import 'package:edu_connect/domain/entities/student_entity.dart';

/// Contract for student profile CRUD and queries.
abstract class StudentRepository {
  Future<List<StudentEntity>> getStudents({
    required String schoolId,
    String? classId,
    String? sectionId,
    int? limit,
    String? startAfterId,
  });

  Future<StudentEntity?> getStudentById(String studentId);

  Future<StudentEntity> createStudent(StudentEntity student);

  Future<StudentEntity> updateStudent(StudentEntity student);

  Future<void> deleteStudent(String studentId);

  Future<List<StudentEntity>> searchStudents({
    required String schoolId,
    required String query,
    int limit = 20,
  });
}
