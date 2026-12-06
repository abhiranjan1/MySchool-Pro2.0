/// A single school operating-expense record (rent, utilities, supplies...).
class ExpenseEntity {
  const ExpenseEntity({
    required this.id,
    required this.schoolId,
    required this.category,
    required this.amount,
    required this.date,
    required this.paidTo,
    required this.recordedBy,
    this.description,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String category;
  final double amount;
  final DateTime date;
  final String paidTo;
  final String recordedBy;
  final String? description;
  final Map<String, dynamic> metadata;

  ExpenseEntity copyWith({
    String? id,
    String? schoolId,
    String? category,
    double? amount,
    DateTime? date,
    String? paidTo,
    String? recordedBy,
    String? description,
    Map<String, dynamic>? metadata,
  }) {
    return ExpenseEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      paidTo: paidTo ?? this.paidTo,
      recordedBy: recordedBy ?? this.recordedBy,
      description: description ?? this.description,
      metadata: metadata ?? this.metadata,
    );
  }
}
