import 'package:edu_connect/domain/entities/homework_entity.dart';

/// Contract for homework and assignment management.
abstract class HomeworkRepository {
  Future<List<HomeworkEntity>> getHomeworkByClass({
    required String schoolId,
    required String classId,
    required String sectionId,
    HomeworkStatus? status,
  });

  Future<HomeworkEntity?> getHomeworkById(String homeworkId);

  Future<HomeworkEntity> createHomework(HomeworkEntity homework);

  Future<HomeworkEntity> updateHomework(HomeworkEntity homework);

  Future<void> deleteHomework(String homeworkId);
}
