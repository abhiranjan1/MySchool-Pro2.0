import 'package:edu_connect/domain/entities/fee_entity.dart';

/// Contract for fee management and payment tracking.
abstract class FeeRepository {
  Future<List<FeeEntity>> getFeesByStudent({
    required String studentId,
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
