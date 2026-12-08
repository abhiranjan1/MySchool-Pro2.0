import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/library_book_entity.dart';
import 'package:edu_connect/presentation/providers/library_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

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

    return DefaultTabController(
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
            padding: const EdgeInsets.all(16),
            itemCount: books.length,
            itemBuilder: (_, i) {
              final b = books[i];
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.menu_book,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    b.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(b.author),
                  trailing: Text(
                    '${b.availableCopies} available',
                    style: Theme.of(context).textTheme.bodySmall,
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
