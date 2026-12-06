import 'package:edu_connect/domain/entities/online_class_entity.dart';

/// Contract for scheduled/live online classes for a class section.
abstract class OnlineClassRepository {
  Future<List<OnlineClassEntity>> getClassesByClass({
    required String schoolId,
    required String classId,
    required String sectionId,
  });

  Future<OnlineClassEntity> createClass(OnlineClassEntity onlineClass);

  Future<OnlineClassEntity> updateClass(OnlineClassEntity onlineClass);

  Future<void> deleteClass(String classId);
}
