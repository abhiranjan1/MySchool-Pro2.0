import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/barcode_scanner_page.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/library_book_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/library_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Opens the "Add Book"/"Edit Book" dialog. Passing [existing] switches it
/// to edit mode: fields are pre-filled and saving calls
/// LibraryBooksNotifier.editBook instead of addBook. The backend
/// (LibraryRepository.createBook/updateBook) has always supported both; no
/// screen ever exposed editing, so a catalogued book's details (other than
/// via direct Firestore edits) could never be corrected once added. The
/// ISBN field has a barcode-scan button next to it, since typing a 13-digit
/// ISBN by hand is exactly the kind of thing a library barcode scanner
/// exists to avoid.
Future<void> openAddBookDialog(
  BuildContext context,
  WidgetRef ref, {
  LibraryBookEntity? existing,
}) async {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController(text: existing?.title ?? '');
  final authorController = TextEditingController(text: existing?.author ?? '');
  final categoryController = TextEditingController(
    text: existing?.category ?? '',
  );
  final copiesController = TextEditingController(
    text: existing == null ? '1' : '${existing.totalCopies}',
  );
  final isbnController = TextEditingController(text: existing?.isbn ?? '');

  Future<void> scanIsbn() async {
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const BarcodeScannerPage(
          title: 'Scan book barcode',
          instructions: "Point the camera at the book's barcode or ISBN",
        ),
      ),
    );
    if (scanned != null) isbnController.text = scanned;
  }

  final saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text(existing == null ? 'Add Book' : 'Edit Book'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: authorController,
                  decoration: const InputDecoration(labelText: 'Author'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    hintText: 'Fiction, Science, Reference…',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: copiesController,
                  decoration: InputDecoration(
                    labelText: 'Copies',
                    helperText: existing != null
                        ? '${existing.totalCopies - existing.availableCopies} currently issued'
                        : null,
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    if (n == null || n < 1) return 'Enter a number ≥ 1';
                    if (existing != null) {
                      final issued = existing.totalCopies - existing.availableCopies;
                      if (n < issued) {
                        return '$issued ${issued == 1 ? 'copy is' : 'copies are'} currently issued';
                      }
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: isbnController,
                  decoration: InputDecoration(
                    labelText: 'ISBN (optional)',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.qr_code_scanner),
                      tooltip: 'Scan barcode',
                      onPressed: () async {
                        await scanIsbn();
                        setDialogState(() {});
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: Text(existing == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    ),
  );

  if (saved != true) return;
  final totalCopies = int.parse(copiesController.text.trim());
  final isbn = isbnController.text.trim().isEmpty
      ? null
      : isbnController.text.trim();

  if (existing == null) {
    final book = LibraryBookEntity(
      id: 'book_${DateTime.now().microsecondsSinceEpoch}',
      schoolId: ref.read(currentSchoolIdProvider),
      title: titleController.text.trim(),
      author: authorController.text.trim(),
      category: categoryController.text.trim(),
      totalCopies: totalCopies,
      availableCopies: totalCopies,
      isbn: isbn,
    );
    await ref.read(libraryBooksProvider.notifier).addBook(book);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${book.title} added to catalog')),
      );
    }
  } else {
    // Keep availableCopies consistent with the new totalCopies: the delta
    // between old and new total is applied to available too, so issued
    // copies (totalCopies - availableCopies) stays the same.
    final issued = existing.totalCopies - existing.availableCopies;
    final updated = existing.copyWith(
      title: titleController.text.trim(),
      author: authorController.text.trim(),
      category: categoryController.text.trim(),
      totalCopies: totalCopies,
      availableCopies: totalCopies - issued,
      isbn: isbn,
    );
    await ref.read(libraryBooksProvider.notifier).editBook(updated);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${updated.title} updated')),
      );
    }
  }
}

Future<void> _confirmDeleteBook(
  BuildContext context,
  WidgetRef ref,
  LibraryBookEntity book,
) async {
  if (book.availableCopies < book.totalCopies) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'This book still has copies issued to students — wait for them to be returned before deleting it.',
        ),
      ),
    );
    return;
  }
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete this book?'),
      content: Text('"${book.title}" will be removed from the catalog.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await ref.read(libraryBooksProvider.notifier).removeBook(book.id);
  }
}

class LibraryAdminScreen extends ConsumerWidget {
  const LibraryAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(libraryBooksProvider);
    final issuedAsync = ref.watch(issuedBooksProvider);

    final totalBooks =
        booksAsync.valueOrNull?.fold<int>(0, (sum, b) => sum + b.totalCopies) ??
        0;
    final issuedCount =
        issuedAsync.valueOrNull?.where((i) => i.returnedAt == null).length ?? 0;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openAddBookDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Books',
                      value: '$totalBooks',
                      icon: Icons.menu_book,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Issued',
                      value: '$issuedCount',
                      icon: Icons.book,
                    ),
                  ),
                ],
              ),
            ),
            TabBar(
              labelColor: AppColors.primary,
              tabs: const [
                Tab(text: 'Books'),
                Tab(text: 'Issued'),
                Tab(text: 'Fines'),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [_BooksTab(), _IssuedTab(), _FinesTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BooksTab extends ConsumerWidget {
  const _BooksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(libraryBooksProvider);
    return booksAsync.when(
      loading: () => const ShimmerList(itemCount: 5),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load books',
        message: '$err',
      ),
      data: (books) {
        if (books.isEmpty) {
          return const EmptyState(
            icon: Icons.menu_book,
            title: 'No books yet',
            message: 'Add books to the library catalog to see them here.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(libraryBooksProvider.notifier).refresh(),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: books.length,
            itemBuilder: (_, i) {
              final b = books[i];
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: EdgeInsets.zero,
                child: ListTile(
                  onTap: () =>
                      openAddBookDialog(context, ref, existing: b),
                  leading: const Icon(
                    Icons.menu_book,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    b.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(b.author),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${b.availableCopies} available',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18),
                        tooltip: 'Delete',
                        onPressed: () => _confirmDeleteBook(context, ref, b),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _IssuedTab extends ConsumerWidget {
  const _IssuedTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issuedAsync = ref.watch(issuedBooksProvider);
    final booksAsync = ref.watch(libraryBooksProvider);

    return issuedAsync.when(
      loading: () => const ShimmerList(itemCount: 4),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load issued books',
        message: '$err',
      ),
      data: (issued) {
        final active = issued.where((i) => i.returnedAt == null).toList();
        if (active.isEmpty) {
          return const EmptyState(
            icon: Icons.book_outlined,
            title: 'No books issued',
            message: 'Issued books will appear here.',
          );
        }
        final books = booksAsync.valueOrNull ?? const <LibraryBookEntity>[];
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: active.length,
          itemBuilder: (_, i) {
            final item = active[i];
            final overdue = item.dueDate.isBefore(DateTime.now());
            final students = ref.watch(studentListProvider).valueOrNull ??
                const [];
            final studentMatches = students.where(
              (s) => s.id == item.studentId,
            );
            final student = studentMatches.isEmpty
                ? null
                : studentMatches.first;
            final bookMatches = books.where((b) => b.id == item.bookId);
            final book = bookMatches.isEmpty ? null : bookMatches.first;
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(student?.fullName ?? item.studentId),
                subtitle: Text(book?.title ?? item.bookId),
                trailing: Text(
                  overdue
                      ? 'Overdue'
                      : 'Due ${DateFormat('MMM d').format(item.dueDate)}',
                  style: TextStyle(
                    color: overdue ? AppColors.error : AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _FinesTab extends ConsumerWidget {
  const _FinesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issuedAsync = ref.watch(issuedBooksProvider);
    return issuedAsync.when(
      loading: () => const ShimmerList(itemCount: 3),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load fines',
        message: '$err',
      ),
      data: (issued) {
        final fined = issued.where((i) => i.fineAmount > 0).toList();
        if (fined.isEmpty) {
          return const EmptyState(
            icon: Icons.check_circle_outline,
            title: 'No pending fines',
            message: 'Outstanding library fines will appear here.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: fined.length,
          itemBuilder: (_, i) {
            final f = fined[i];
            final students = ref.watch(studentListProvider).valueOrNull ??
                const [];
            final studentMatches = students.where(
              (s) => s.id == f.studentId,
            );
            final student = studentMatches.isEmpty
                ? null
                : studentMatches.first;
            final daysLate = DateTime.now().difference(f.dueDate).inDays;
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student?.fullName ?? f.studentId,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          daysLate > 0 ? '$daysLate days late' : 'Due today',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${f.fineAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                    ),
                    onPressed: () =>
                        ref.read(issuedBooksProvider.notifier).waiveFine(f.id),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
