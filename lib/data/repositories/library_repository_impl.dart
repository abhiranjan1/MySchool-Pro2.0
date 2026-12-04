import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/library_book_model.dart';
import 'package:edu_connect/domain/entities/library_book_entity.dart';
import 'package:edu_connect/domain/repositories/library_repository.dart';

/// Firestore-backed library repository with demo-mode fallback.
class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _booksCollection =>
      _firestore.collection(FirestoreCollections.libraryBooks);

  CollectionReference<Map<String, dynamic>> get _issuedCollection =>
      _firestore.collection(FirestoreCollections.issuedBooks);

  @override
  Future<List<LibraryBookEntity>> getBooks({
    required String schoolId,
    String? category,
  }) async {
    if (_useDemoMode) {
      var results = MockData.libraryBooks
          .where((b) => b.schoolId == schoolId)
          .toList();
      if (category != null) {
        results = results.where((b) => b.category == category).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _booksCollection.where(
      'schoolId',
      isEqualTo: schoolId,
    );
    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    final snapshot = await query.orderBy('title').get();
    return snapshot.docs.map(LibraryBookModel.fromFirestore).toList();
  }

  @override
  Future<LibraryBookEntity> createBook(LibraryBookEntity book) async {
    if (_useDemoMode) {
      final model = LibraryBookModel.fromEntity(book);
      MockData.libraryBooks.add(model);
      return model;
    }
    final model = LibraryBookModel.fromEntity(book);
    final docRef = book.id.isEmpty
        ? _booksCollection.doc()
        : _booksCollection.doc(book.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return LibraryBookModel.fromFirestore(created);
  }

  @override
  Future<LibraryBookEntity> updateBook(LibraryBookEntity book) async {
    if (_useDemoMode) {
      final index = MockData.libraryBooks.indexWhere((b) => b.id == book.id);
      if (index == -1) throw StateError('Book not found: ${book.id}');
      final model = LibraryBookModel.fromEntity(book);
      MockData.libraryBooks[index] = model;
      return model;
    }
    final model = LibraryBookModel.fromEntity(book);
    await _booksCollection.doc(book.id).update(model.toFirestore());
    final updated = await _booksCollection.doc(book.id).get();
    return LibraryBookModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteBook(String bookId) async {
    if (_useDemoMode) {
      MockData.libraryBooks.removeWhere((b) => b.id == bookId);
      return;
    }
    await _booksCollection.doc(bookId).delete();
  }

  @override
  Future<List<IssuedBookEntity>> getIssuedBooks({
    required String schoolId,
    bool onlyOutstanding = false,
  }) async {
    if (_useDemoMode) {
      var results = MockData.issuedBooks
          .where((i) => i.schoolId == schoolId)
          .toList();
      if (onlyOutstanding) {
        results = results.where((i) => !i.isReturned).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _issuedCollection.where(
      'schoolId',
      isEqualTo: schoolId,
    );
    final snapshot = await query.get();
    var results = snapshot.docs.map(IssuedBookModel.fromFirestore).toList();
    if (onlyOutstanding) {
      results = results.where((i) => !i.isReturned).toList();
    }
    return results;
  }

  @override
  Future<IssuedBookEntity> issueBook({
    required String schoolId,
    required String bookId,
    required String studentId,
    required DateTime dueDate,
  }) async {
    final issued = IssuedBookModel(
      id: 'issued_${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      bookId: bookId,
      studentId: studentId,
      issuedAt: DateTime.now(),
      dueDate: dueDate,
    );

    if (_useDemoMode) {
      MockData.issuedBooks.add(issued);
      final bookIndex = MockData.libraryBooks.indexWhere((b) => b.id == bookId);
      if (bookIndex != -1) {
        final book = MockData.libraryBooks[bookIndex];
        MockData.libraryBooks[bookIndex] = LibraryBookModel.fromEntity(
          book.copyWith(availableCopies: book.availableCopies - 1),
        );
      }
      return issued;
    }

    final docRef = _issuedCollection.doc(issued.id);
    await docRef.set(issued.toFirestore());
    await _booksCollection.doc(bookId).update({
      'availableCopies': FieldValue.increment(-1),
    });
    final created = await docRef.get();
    return IssuedBookModel.fromFirestore(created);
  }

  @override
  Future<IssuedBookEntity> returnBook(String issuedBookId) async {
    if (_useDemoMode) {
      final index = MockData.issuedBooks.indexWhere(
        (i) => i.id == issuedBookId,
      );
      if (index == -1) throw StateError('Issued book not found: $issuedBookId');
      final issued = MockData.issuedBooks[index];
      final updated = IssuedBookModel.fromEntity(
        issued.copyWith(returnedAt: DateTime.now()),
      );
      MockData.issuedBooks[index] = updated;
      final bookIndex = MockData.libraryBooks.indexWhere(
        (b) => b.id == issued.bookId,
      );
      if (bookIndex != -1) {
        final book = MockData.libraryBooks[bookIndex];
        MockData.libraryBooks[bookIndex] = LibraryBookModel.fromEntity(
          book.copyWith(availableCopies: book.availableCopies + 1),
        );
      }
      return updated;
    }

    final docRef = _issuedCollection.doc(issuedBookId);
    final doc = await docRef.get();
    final issued = IssuedBookModel.fromFirestore(doc);
    await docRef.update({'returnedAt': FieldValue.serverTimestamp()});
    await _booksCollection.doc(issued.bookId).update({
      'availableCopies': FieldValue.increment(1),
    });
    final updated = await docRef.get();
    return IssuedBookModel.fromFirestore(updated);
  }

  @override
  Future<void> waiveFine(String issuedBookId) async {
    if (_useDemoMode) {
      final index = MockData.issuedBooks.indexWhere(
        (i) => i.id == issuedBookId,
      );
      if (index == -1) return;
      final issued = MockData.issuedBooks[index];
      MockData.issuedBooks[index] = IssuedBookModel.fromEntity(
        issued.copyWith(fineAmount: 0),
      );
      return;
    }
    await _issuedCollection.doc(issuedBookId).update({'fineAmount': 0});
  }
}
