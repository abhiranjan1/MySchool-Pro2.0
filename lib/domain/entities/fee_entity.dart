/// Fee invoice or payment record for a student.
enum FeeStatus {
  pending,
  partial,
  paid,
  overdue,
  waived;

  static FeeStatus? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final status in FeeStatus.values) {
      if (status.name.toLowerCase() == normalized) return status;
    }
    return null;
  }
}

class FeeEntity {
  const FeeEntity({
    required this.id,
    required this.studentId,
    required this.schoolId,
    required this.feeType,
    required this.amount,
    required this.dueDate,
    required this.status,
    required this.academicYear,
    required this.createdAt,
    this.paidAmount = 0,
    this.term,
    this.description,
    this.receiptNumber,
    this.paidAt,
    this.metadata = const {},
  });

  final String id;
  final String studentId;
  final String schoolId;
  final String feeType;
  final double amount;
  final double paidAmount;
  final DateTime dueDate;
  final FeeStatus status;
  final String academicYear;
  final String? term;
  final String? description;
  final String? receiptNumber;
  final DateTime? paidAt;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  double get balance => amount - paidAmount;

  bool get isFullyPaid => paidAmount >= amount;

  FeeEntity copyWith({
    String? id,
    String? studentId,
    String? schoolId,
    String? feeType,
    double? amount,
    double? paidAmount,
    DateTime? dueDate,
    FeeStatus? status,
    String? academicYear,
    String? term,
    String? description,
    String? receiptNumber,
    DateTime? paidAt,
    DateTime? createdAt,
    Map<String, dynamic>? metadata,
  }) {
    return FeeEntity(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      schoolId: schoolId ?? this.schoolId,
      feeType: feeType ?? this.feeType,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      academicYear: academicYear ?? this.academicYear,
      term: term ?? this.term,
      description: description ?? this.description,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      paidAt: paidAt ?? this.paidAt,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
    );
  }
}
