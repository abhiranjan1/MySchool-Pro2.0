import 'package:edu_connect/domain/entities/staff_entity.dart';

/// Contract for non-teaching staff records.
abstract class StaffRepository {
  Future<List<StaffEntity>> getStaff({
    required String schoolId,
    String? role,
  });

  Future<StaffEntity> createStaff(StaffEntity staff);

  Future<StaffEntity> updateStaff(StaffEntity staff);

  Future<void> deleteStaff(String staffId);
}
