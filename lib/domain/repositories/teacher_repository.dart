import 'package:edu_connect/domain/entities/teacher_entity.dart';

/// Contract for teacher profile CRUD and queries.
abstract class TeacherRepository {
  Future<List<TeacherEntity>> getTeachers({
    required String schoolId,
    String? classId,
    String? sectionId,
    int? limit,
    String? startAfterId,
  });

  Future<TeacherEntity?> getTeacherById(String teacherId);

  Future<TeacherEntity> createTeacher(TeacherEntity teacher);

  Future<TeacherEntity> updateTeacher(TeacherEntity teacher);

  Future<void> deleteTeacher(String teacherId);

  Future<List<TeacherEntity>> searchTeachers({
    required String schoolId,
    required String query,
    int limit = 20,
  });
}
