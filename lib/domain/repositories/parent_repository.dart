import 'package:edu_connect/domain/entities/parent_entity.dart';

/// Contract for parent/guardian profile management.
abstract class ParentRepository {
  Future<List<ParentEntity>> getParents({
    required String schoolId,
    String? query,
  });

  Future<ParentEntity?> getParentById(String parentId);

  Future<ParentEntity> createParent(ParentEntity parent);

  Future<ParentEntity> updateParent(ParentEntity parent);

  Future<void> deleteParent(String parentId);
}
