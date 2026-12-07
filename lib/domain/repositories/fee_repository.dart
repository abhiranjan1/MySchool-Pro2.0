import 'package:edu_connect/domain/entities/fee_entity.dart';

/// Contract for fee management and payment tracking.
abstract class FeeRepository {
  // `schoolId` is required (not just `studentId`) so the Firestore query
  // can filter on it directly: Firestore security rules reject a list
  // query outright (permission-denied, even when every matched document
  // would actually pass) unless every field the "allow read" rule reads
  // from resource.data is also constrained by an equality filter in the
  // query itself. The fees rule checks resource.data.schoolId, so it must
  // appear in the query, not just studentId.
  Future<List<FeeEntity>> getFeesByStudent({
    required String studentId,
    required String schoolId,
    String? academicYear,
    FeeStatus? status,
  });

  Future<FeeEntity?> getFeeById(String feeId);

  Future<FeeEntity> recordPayment({
    required String feeId,
    required double amount,
    String? receiptNumber,
  });

  Future<List<FeeEntity>> getOverdueFees({
    required String schoolId,
    String? classId,
  });

  Future<FeeEntity> createFee(FeeEntity fee);

  Future<FeeEntity> updateFee(FeeEntity fee);
}
