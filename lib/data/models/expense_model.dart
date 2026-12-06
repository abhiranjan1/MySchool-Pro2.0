import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/expense_entity.dart';

/// Firestore / JSON serialization support for [ExpenseEntity].
class ExpenseModel extends ExpenseEntity {
  const ExpenseModel({
    required super.id,
    required super.schoolId,
    required super.category,
    required super.amount,
    required super.date,
    required super.paidTo,
    required super.recordedBy,
    super.description,
    super.metadata = const {},
  });

  factory ExpenseModel.fromEntity(ExpenseEntity entity) {
    return ExpenseModel(
      id: entity.id,
      schoolId: entity.schoolId,
      category: entity.category,
      amount: entity.amount,
      date: entity.date,
      paidTo: entity.paidTo,
      recordedBy: entity.recordedBy,
      description: entity.description,
      metadata: entity.metadata,
    );
  }

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      category: json['category'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: ModelSerialization.parseDateTime(json['date']) ?? DateTime.now(),
      paidTo: json['paidTo'] as String? ?? '',
      recordedBy: json['recordedBy'] as String? ?? '',
      description: json['description'] as String?,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory ExpenseModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return ExpenseModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'category': category,
      'amount': amount,
      'date': ModelSerialization.toFirestoreDateTime(date),
      'paidTo': paidTo,
      'recordedBy': recordedBy,
      'description': description,
      'metadata': metadata,
    };
  }
}
