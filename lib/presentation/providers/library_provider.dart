import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/library_book_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final libraryBooksProvider =
    AsyncNotifierProvider<LibraryBooksNotifier, List<LibraryBookEntity>>(
      LibraryBooksNotifier.new,
    );

class LibraryBooksNotifier extends AsyncNotifier<List<LibraryBookEntity>> {
  @override
  Future<List<LibraryBookEntity>> build() => _fetch();

  Future<List<LibraryBookEntity>> _fetch() async {
    final repo = ref.read(libraryRepositoryProvider);
    return repo.getBooks(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addBook(LibraryBookEntity book) async {
    final repo = ref.read(libraryRepositoryProvider);
    await repo.createBook(book);
    await refresh();
  }

  Future<void> editBook(LibraryBookEntity book) async {
    final repo = ref.read(libraryRepositoryProvider);
    await repo.updateBook(book);
    await refresh();
  }

  Future<void> removeBook(String bookId) async {
    final repo = ref.read(libraryRepositoryProvider);
    await repo.deleteBook(bookId);
    await refresh();
  }
}

final issuedBooksProvider =
    AsyncNotifierProvider<IssuedBooksNotifier, List<IssuedBookEntity>>(
      IssuedBooksNotifier.new,
    );

class IssuedBooksNotifier extends AsyncNotifier<List<IssuedBookEntity>> {
  @override
  Future<List<IssuedBookEntity>> build() => _fetch();

  Future<List<IssuedBookEntity>> _fetch() async {
    final repo = ref.read(libraryRepositoryProvider);
    return repo.getIssuedBooks(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> returnBook(String issuedBookId) async {
    final repo = ref.read(libraryRepositoryProvider);
    await repo.returnBook(issuedBookId);
    await refresh();
    await ref.read(libraryBooksProvider.notifier).refresh();
  }

  Future<void> waiveFine(String issuedBookId) async {
    final repo = ref.read(libraryRepositoryProvider);
    await repo.waiveFine(issuedBookId);
    await refresh();
  }
}
