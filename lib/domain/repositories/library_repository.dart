import 'package:edu_connect/domain/entities/library_book_entity.dart';

/// Contract for library catalog and circulation management.
abstract class LibraryRepository {
  Future<List<LibraryBookEntity>> getBooks({
    required String schoolId,
    String? category,
  });

  Future<LibraryBookEntity> createBook(LibraryBookEntity book);

  Future<LibraryBookEntity> updateBook(LibraryBookEntity book);

  Future<void> deleteBook(String bookId);

  Future<List<IssuedBookEntity>> getIssuedBooks({
    required String schoolId,
    bool onlyOutstanding = false,
  });

  Future<IssuedBookEntity> issueBook({
    required String schoolId,
    required String bookId,
    required String studentId,
    required DateTime dueDate,
  });

  Future<IssuedBookEntity> returnBook(String issuedBookId);

  Future<void> waiveFine(String issuedBookId);
}
