import 'package:edu_connect/domain/entities/school_entity.dart';

/// Contract for managing tenant (school) records from the Super Admin panel.
abstract class SchoolRepository {
  Future<List<SchoolEntity>> getSchools();

  Future<SchoolEntity?> getSchoolById(String schoolId);

  Future<SchoolEntity> createSchool(SchoolEntity school);

  Future<SchoolEntity> updateSchool(SchoolEntity school);

  Future<void> deleteSchool(String schoolId);

  Future<SchoolEntity> setSchoolActive({
    required String schoolId,
    required bool isActive,
  });

  Future<SchoolEntity> addPaymentRecord({
    required String schoolId,
    required SchoolPaymentRecord record,
  });
}
