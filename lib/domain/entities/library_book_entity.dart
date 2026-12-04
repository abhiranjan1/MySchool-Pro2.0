/// A catalogued library book available for issue.
class LibraryBookEntity {
  const LibraryBookEntity({
    required this.id,
    required this.schoolId,
    required this.title,
    required this.author,
    required this.category,
    required this.totalCopies,
    required this.availableCopies,
    this.isbn,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String title;
  final String author;
  final String? isbn;
  final String category;
  final int totalCopies;
  final int availableCopies;
  final Map<String, dynamic> metadata;

  bool get isAvailable => availableCopies > 0;

  LibraryBookEntity copyWith({
    String? id,
    String? schoolId,
    String? title,
    String? author,
    String? isbn,
    String? category,
    int? totalCopies,
    int? availableCopies,
    Map<String, dynamic>? metadata,
  }) {
    return LibraryBookEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      category: category ?? this.category,
      totalCopies: totalCopies ?? this.totalCopies,
      availableCopies: availableCopies ?? this.availableCopies,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// A book copy currently issued to a student.
class IssuedBookEntity {
  const IssuedBookEntity({
    required this.id,
    required this.schoolId,
    required this.bookId,
    required this.studentId,
    required this.issuedAt,
    required this.dueDate,
    this.returnedAt,
    this.fineAmount = 0,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String bookId;
  final String studentId;
  final DateTime issuedAt;
  final DateTime dueDate;
  final DateTime? returnedAt;
  final double fineAmount;
  final Map<String, dynamic> metadata;

  bool get isReturned => returnedAt != null;

  bool get isOverdue =>
      !isReturned && dueDate.isBefore(DateTime.now());

  IssuedBookEntity copyWith({
    String? id,
    String? schoolId,
    String? bookId,
    String? studentId,
    DateTime? issuedAt,
    DateTime? dueDate,
    DateTime? returnedAt,
    double? fineAmount,
    Map<String, dynamic>? metadata,
  }) {
    return IssuedBookEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      bookId: bookId ?? this.bookId,
      studentId: studentId ?? this.studentId,
      issuedAt: issuedAt ?? this.issuedAt,
      dueDate: dueDate ?? this.dueDate,
      returnedAt: returnedAt ?? this.returnedAt,
      fineAmount: fineAmount ?? this.fineAmount,
      metadata: metadata ?? this.metadata,
    );
  }
}
