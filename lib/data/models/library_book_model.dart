import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/library_book_entity.dart';

class LibraryBookModel extends LibraryBookEntity {
  const LibraryBookModel({
    required super.id,
    required super.schoolId,
    required super.title,
    required super.author,
    required super.category,
    required super.totalCopies,
    required super.availableCopies,
    super.isbn,
    super.metadata = const {},
  });

  factory LibraryBookModel.fromEntity(LibraryBookEntity entity) {
    return LibraryBookModel(
      id: entity.id,
      schoolId: entity.schoolId,
      title: entity.title,
      author: entity.author,
      isbn: entity.isbn,
      category: entity.category,
      totalCopies: entity.totalCopies,
      availableCopies: entity.availableCopies,
      metadata: entity.metadata,
    );
  }

  factory LibraryBookModel.fromJson(Map<String, dynamic> json) {
    return LibraryBookModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      isbn: json['isbn'] as String?,
      category: json['category'] as String? ?? 'General',
      totalCopies: (json['totalCopies'] as num?)?.toInt() ?? 0,
      availableCopies: (json['availableCopies'] as num?)?.toInt() ?? 0,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory LibraryBookModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return LibraryBookModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'totalCopies': totalCopies,
      'availableCopies': availableCopies,
      'metadata': metadata,
    };
  }
}

class IssuedBookModel extends IssuedBookEntity {
  const IssuedBookModel({
    required super.id,
    required super.schoolId,
    required super.bookId,
    required super.studentId,
    required super.issuedAt,
    required super.dueDate,
    super.returnedAt,
    super.fineAmount = 0,
    super.metadata = const {},
  });

  factory IssuedBookModel.fromEntity(IssuedBookEntity entity) {
    return IssuedBookModel(
      id: entity.id,
      schoolId: entity.schoolId,
      bookId: entity.bookId,
      studentId: entity.studentId,
      issuedAt: entity.issuedAt,
      dueDate: entity.dueDate,
      returnedAt: entity.returnedAt,
      fineAmount: entity.fineAmount,
      metadata: entity.metadata,
    );
  }

  factory IssuedBookModel.fromJson(Map<String, dynamic> json) {
    return IssuedBookModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      bookId: json['bookId'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      issuedAt:
          ModelSerialization.parseDateTime(json['issuedAt']) ?? DateTime.now(),
      dueDate:
          ModelSerialization.parseDateTime(json['dueDate']) ?? DateTime.now(),
      returnedAt: ModelSerialization.parseDateTime(json['returnedAt']),
      fineAmount: (json['fineAmount'] as num?)?.toDouble() ?? 0,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory IssuedBookModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return IssuedBookModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'bookId': bookId,
      'studentId': studentId,
      'issuedAt': ModelSerialization.toFirestoreDateTime(issuedAt),
      'dueDate': ModelSerialization.toFirestoreDateTime(dueDate),
      'returnedAt': ModelSerialization.toFirestoreDateTime(returnedAt),
      'fineAmount': fineAmount,
      'metadata': metadata,
    };
  }
}
