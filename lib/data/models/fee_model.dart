import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';

class FeeModel extends FeeEntity {
  const FeeModel({
    required super.id,
    required super.studentId,
    required super.schoolId,
    required super.feeType,
    required super.amount,
    required super.dueDate,
    required super.status,
    required super.academicYear,
    required super.createdAt,
    super.paidAmount = 0,
    super.term,
    super.description,
    super.receiptNumber,
    super.paidAt,
    super.metadata = const {},
  });

  factory FeeModel.fromEntity(FeeEntity entity) {
    return FeeModel(
      id: entity.id,
      studentId: entity.studentId,
      schoolId: entity.schoolId,
      feeType: entity.feeType,
      amount: entity.amount,
      paidAmount: entity.paidAmount,
      dueDate: entity.dueDate,
      status: entity.status,
      academicYear: entity.academicYear,
      term: entity.term,
      description: entity.description,
      receiptNumber: entity.receiptNumber,
      paidAt: entity.paidAt,
      createdAt: entity.createdAt,
      metadata: entity.metadata,
    );
  }

  factory FeeModel.fromJson(Map<String, dynamic> json) {
    return FeeModel(
      id: json['id'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      feeType: json['feeType'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      dueDate:
          ModelSerialization.parseDateTime(json['dueDate']) ?? DateTime.now(),
      status:
          FeeStatus.fromString(json['status'] as String?) ?? FeeStatus.pending,
      academicYear: json['academicYear'] as String? ?? '',
      term: json['term'] as String?,
      description: json['description'] as String?,
      receiptNumber: json['receiptNumber'] as String?,
      paidAt: ModelSerialization.parseDateTime(json['paidAt']),
      createdAt:
          ModelSerialization.parseDateTime(json['createdAt']) ?? DateTime.now(),
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory FeeModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return FeeModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'schoolId': schoolId,
      'feeType': feeType,
      'amount': amount,
      'paidAmount': paidAmount,
      'dueDate': dueDate.toIso8601String(),
      'status': status.name,
      'academicYear': academicYear,
      'term': term,
      'description': description,
      'receiptNumber': receiptNumber,
      'paidAt': paidAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'metadata': metadata,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'schoolId': schoolId,
      'feeType': feeType,
      'amount': amount,
      'paidAmount': paidAmount,
      'dueDate': ModelSerialization.toFirestoreDateTime(dueDate),
      'status': status.name,
      'academicYear': academicYear,
      'term': term,
      'description': description,
      'receiptNumber': receiptNumber,
      'paidAt': ModelSerialization.toFirestoreDateTime(paidAt),
      'createdAt': ModelSerialization.toFirestoreDateTime(createdAt),
      'metadata': metadata,
    };
  }

  FeeEntity toEntity() => this;
}
