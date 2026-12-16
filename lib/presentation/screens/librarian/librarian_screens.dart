import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/barcode_scanner_page.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/library_book_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/library_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:edu_connect/presentation/screens/admin/library_admin_screen.dart'
    show openAddBookDialog;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Unused duplicate of the real [LibrarianDashboard] in
/// librarian_dashboard.dart - app_router.dart imports this file with
/// `hide LibrarianDashboard` specifically to avoid colliding with this one.
/// Left untouched.
class LibrarianDashboard extends StatelessWidget {
  const LibrarianDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const StatCard(
            label: 'Books Issued',
            value: '342',
            icon: Icons.menu_book,
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Overdue',
                  value: '18',
                  icon: Icons.warning,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Available',
                  value: '4,820',
                  icon: Icons.library_books,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Issue Book'),
                onPressed: () => context.go('/librarian/issue'),
              ),
              ActionChip(
                label: const Text('Return Book'),
                onPressed: () => context.go('/librarian/return'),
              ),
              ActionChip(
                label: const Text('Search'),
                onPressed: () => context.go('/librarian/search'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: ListTile(
              leading: Icon(
                Icons.local_library,
                color: AppColors.roleLibrarian,
              ),
              title: const Text('Issue / Return'),
              subtitle: const Text('Scan barcode to process'),
              trailing: const Icon(Icons.qr_code_scanner),
              onTap: () => context.go('/librarian/issue'),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Books catalog
// ---------------------------------------------------------------------------

class BooksScreen extends ConsumerStatefulWidget {
  const BooksScreen({super.key});

  @override
  ConsumerState<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends ConsumerState<BooksScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(libraryBooksProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openAddBookDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Book'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Filter by title or author...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: booksAsync.when(
            loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
            error: (error, _) => EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load books',
              message: '$error',
              isError: true,
              actionLabel: 'Retry',
              onAction: () => ref.read(libraryBooksProvider.notifier).refresh(),
            ),
            data: (books) {
              final filtered = _query.isEmpty
                  ? books
                  : books
                      .where(
                        (b) =>
                            b.title.toLowerCase().contains(_query.toLowerCase()) ||
                            b.author.toLowerCase().contains(_query.toLowerCase()),
                      )
                      .toList();

              if (filtered.isEmpty) {
                return const EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'No books found',
                  message: 'Try a different search term.',
                );
              }

              return RefreshIndicator(
                onRefresh: () => ref.read(libraryBooksProvider.notifier).refresh(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => _BookTile(book: filtered[i]),
                ),
              );
            },
            ),
          ),
        ],
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});

  final LibraryBookEntity book;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(Icons.book, color: AppColors.roleLibrarian),
        title: Text(book.title),
        subtitle: Text('${book.author} · ${book.category}'),
        trailing: Chip(
          label: Text(
            '${book.availableCopies} of ${book.totalCopies} available',
            style: const TextStyle(fontSize: 11),
          ),
          backgroundColor: book.isAvailable
              ? AppColors.success.withValues(alpha: 0.15)
              : AppColors.error.withValues(alpha: 0.12),
          labelStyle: TextStyle(
            color: book.isAvailable ? AppColors.success : AppColors.error,
          ),
          padding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Issue book
// ---------------------------------------------------------------------------

class IssueBookScreen extends ConsumerStatefulWidget {
  const IssueBookScreen({super.key});

  @override
  ConsumerState<IssueBookScreen> createState() => _IssueBookScreenState();
}

class _IssueBookScreenState extends ConsumerState<IssueBookScreen> {
  String? _bookId;
  String? _studentId;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 14));
  bool _submitting = false;

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  /// Scans a book's barcode and matches it against a catalogued book's ISBN
  /// — the thing the librarian dashboard's "Scan barcode to process" tile
  /// has always promised but this screen never actually did. Only matches
  /// against books already in the catalog; it doesn't create new ones (use
  /// "Add Book" for that, which has its own scan-to-fill-ISBN button).
  Future<void> _scanBookBarcode() async {
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const BarcodeScannerPage(
          title: 'Scan book barcode',
          instructions: "Point the camera at the book's barcode or ISBN",
        ),
      ),
    );
    if (scanned == null || !mounted) return;

    final books = ref.read(libraryBooksProvider).valueOrNull ?? const [];
    final matches = books.where((b) => b.isbn == scanned);
    if (matches.isEmpty) {
      context.showErrorSnackBar(
        'No catalogued book matches that barcode — add it via "Add Book" first.',
      );
      return;
    }
    final matched = matches.first;
    if (matched.availableCopies <= 0) {
      context.showErrorSnackBar('"${matched.title}" has no copies available.');
      return;
    }
    setState(() => _bookId = matched.id);
    context.showSuccessSnackBar('Selected "${matched.title}"');
  }

  Future<void> _submit() async {
    final bookId = _bookId;
    final studentId = _studentId;
    if (bookId == null || studentId == null) {
      context.showErrorSnackBar('Pick a book and a student first');
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(libraryRepositoryProvider).issueBook(
            schoolId: ref.read(currentSchoolIdProvider),
            bookId: bookId,
            studentId: studentId,
            dueDate: _dueDate,
          );
      await ref.read(libraryBooksProvider.notifier).refresh();
      await ref.read(issuedBooksProvider.notifier).refresh();
      if (!mounted) return;
      context.showSuccessSnackBar('Book issued successfully');
      setState(() {
        _bookId = null;
        _studentId = null;
      });
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Could not issue book: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(libraryBooksProvider);
    final studentsAsync = ref.watch(studentListProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: _scanBookBarcode,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan book barcode'),
              ),
              const SizedBox(height: 12),
              studentsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Could not load students: $e'),
                data: (students) => DropdownButtonFormField<String>(
                  initialValue: _studentId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Student',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: students
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(
                            s.fullName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _studentId = v),
                ),
              ),
              const SizedBox(height: 12),
              booksAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Could not load books: $e'),
                data: (books) {
                  final available =
                      books.where((b) => b.availableCopies > 0).toList();
                  return DropdownButtonFormField<String>(
                    initialValue: _bookId,
                    // Without this, the button sizes itself to its widest
                    // item's natural width instead of the available space —
                    // a long "<title> (<n> left)" label then overflows past
                    // the right edge of the field instead of being ellipsized.
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Book',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.menu_book),
                    ),
                    items: available
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(
                              '${b.title} (${b.availableCopies} left)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _bookId = v),
                  );
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Due Date'),
                subtitle: Text(
                  '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                ),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _pickDueDate,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: const Text('Issue Book'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Return book
// ---------------------------------------------------------------------------

class ReturnBookScreen extends ConsumerWidget {
  const ReturnBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issuedAsync = ref.watch(issuedBooksProvider);
    final booksAsync = ref.watch(libraryBooksProvider);
    final studentsAsync = ref.watch(studentListProvider);

    if (issuedAsync.isLoading || booksAsync.isLoading || studentsAsync.isLoading) {
      return const ShimmerList(padding: EdgeInsets.all(16));
    }
    final error = issuedAsync.error ?? booksAsync.error ?? studentsAsync.error;
    if (error != null) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load pending returns',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(issuedBooksProvider.notifier).refresh(),
      );
    }

    final issued = issuedAsync.value!;
    final books = {for (final b in booksAsync.value!) b.id: b};
    final students = {for (final s in studentsAsync.value!) s.id: s};
    final pending = issued.where((i) => !i.isReturned).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

    if (pending.isEmpty) {
      return const EmptyState(
        icon: Icons.task_alt,
        title: 'No books currently issued',
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(issuedBooksProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pending.length,
        itemBuilder: (context, i) {
          final issue = pending[i];
          final book = books[issue.bookId];
          final student = students[issue.studentId];
          return GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(book?.title ?? 'Unknown book'),
              subtitle: Text(
                '${student?.fullName ?? 'Unknown student'} · '
                '${issue.isOverdue ? 'Overdue' : 'Due'} '
                '${issue.dueDate.day}/${issue.dueDate.month}/${issue.dueDate.year}',
              ),
              leading: issue.isOverdue
                  ? const Icon(Icons.warning_amber, color: AppColors.warning)
                  : const Icon(Icons.input),
              trailing: FilledButton.tonal(
                onPressed: () async {
                  await ref
                      .read(issuedBooksProvider.notifier)
                      .returnBook(issue.id);
                  if (context.mounted) {
                    context.showSuccessSnackBar(
                      '${book?.title ?? 'Book'} returned'
                      '${issue.fineAmount > 0 ? ' — fine of ₹${issue.fineAmount.toStringAsFixed(0)} applies' : '. No fine due.'}',
                    );
                  }
                },
                child: const Text('Return'),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fines
// ---------------------------------------------------------------------------

class FinesScreen extends ConsumerWidget {
  const FinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final issuedAsync = ref.watch(issuedBooksProvider);
    final booksAsync = ref.watch(libraryBooksProvider);
    final studentsAsync = ref.watch(studentListProvider);

    if (issuedAsync.isLoading || booksAsync.isLoading || studentsAsync.isLoading) {
      return const ShimmerList(padding: EdgeInsets.all(16));
    }
    final error = issuedAsync.error ?? booksAsync.error ?? studentsAsync.error;
    if (error != null) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load fines',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(issuedBooksProvider.notifier).refresh(),
      );
    }

    final issued = issuedAsync.value!;
    final students = {for (final s in studentsAsync.value!) s.id: s};
    final fined = issued.where((i) => i.fineAmount > 0).toList()
      ..sort((a, b) => b.fineAmount.compareTo(a.fineAmount));
    final total = fined.fold<double>(0, (sum, i) => sum + i.fineAmount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StatCard(
          label: 'Outstanding Fines',
          value: '₹${total.toStringAsFixed(0)}',
          icon: Icons.gavel,
          trend: '${fined.length} record${fined.length == 1 ? '' : 's'}',
        ),
        const SizedBox(height: 16),
        if (fined.isEmpty)
          const EmptyState(
            icon: Icons.sentiment_satisfied_alt,
            title: 'No outstanding fines',
          )
        else
          ...fined.map(
            (issue) {
              final student = students[issue.studentId];
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(student?.fullName ?? 'Unknown student'),
                  subtitle: Text(
                    issue.isReturned
                        ? 'Returned late'
                        : '${issue.dueDate.isBefore(DateTime.now()) ? DateTime.now().difference(issue.dueDate).inDays : 0} days overdue',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('₹${issue.fineAmount.toStringAsFixed(0)}'),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () async {
                          await ref
                              .read(issuedBooksProvider.notifier)
                              .waiveFine(issue.id);
                          if (context.mounted) {
                            context.showSuccessSnackBar(
                              'Fine waived for ${student?.fullName ?? 'student'}',
                            );
                          }
                        },
                        child: const Text('Waive'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Search
// ---------------------------------------------------------------------------

class SearchBooksScreen extends ConsumerStatefulWidget {
  const SearchBooksScreen({super.key});

  @override
  ConsumerState<SearchBooksScreen> createState() => _SearchBooksScreenState();
}

class _SearchBooksScreenState extends ConsumerState<SearchBooksScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(libraryBooksProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            hintText: 'Search by title, author, or category...',
            leading: const Icon(Icons.search),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: booksAsync.when(
            loading: () => const ShimmerList(
              padding: EdgeInsets.symmetric(horizontal: 16),
            ),
            error: (error, _) => EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load books',
              message: '$error',
              isError: true,
            ),
            data: (books) {
              final q = _query.trim().toLowerCase();
              final results = q.isEmpty
                  ? books
                  : books
                      .where(
                        (b) =>
                            b.title.toLowerCase().contains(q) ||
                            b.author.toLowerCase().contains(q) ||
                            b.category.toLowerCase().contains(q),
                      )
                      .toList();

              if (results.isEmpty) {
                return const EmptyState(
                  icon: Icons.search_off,
                  title: 'No matching books',
                  message: 'Try a different title, author, or category.',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: results.length,
                itemBuilder: (context, i) {
                  final b = results[i];
                  return GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.menu_book),
                      title: Text(b.title),
                      subtitle: Text('${b.author} · ${b.category}'),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
