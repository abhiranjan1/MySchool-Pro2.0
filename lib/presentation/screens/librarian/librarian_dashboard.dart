import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/library_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class LibrarianDashboard extends ConsumerWidget {
  const LibrarianDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booksAsync = ref.watch(libraryBooksProvider);
    final issuedAsync = ref.watch(issuedBooksProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.rightFromBracket.data),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            issuedAsync.when(
              loading: () => const StatCard(
                label: 'Books Issued',
                value: '…',
                icon: FontAwesomeIcons.bookOpen.data,
              ),
              error: (error, _) => EmptyState(
                icon: FontAwesomeIcons.circleExclamation.data,
                title: 'Could not load library stats',
                message: '$error',
                isError: true,
                actionLabel: 'Retry',
                onAction: () {
                  ref.read(issuedBooksProvider.notifier).refresh();
                  ref.read(libraryBooksProvider.notifier).refresh();
                },
              ),
              data: (issued) {
                final outstanding = issued.where((i) => !i.isReturned).length;
                final overdue = issued.where((i) => i.isOverdue).length;
                return Column(
                  children: [
                    StatCard(
                      label: 'Books Issued',
                      value: '$outstanding',
                      icon: FontAwesomeIcons.bookOpen.data,
                      trend: overdue > 0 ? '$overdue overdue' : null,
                      trendIsPositive: overdue == 0,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            label: 'Overdue',
                            value: '$overdue',
                            icon: FontAwesomeIcons.triangleExclamation.data,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: booksAsync.when(
                            loading: () => const StatCard(
                              label: 'Available',
                              value: '…',
                              icon: FontAwesomeIcons.bookBookmark.data,
                            ),
                            error: (_, __) => const StatCard(
                              label: 'Available',
                              value: '—',
                              icon: FontAwesomeIcons.bookBookmark.data,
                            ),
                            data: (books) {
                              final available = books.fold<int>(
                                0,
                                (sum, b) => sum + b.availableCopies,
                              );
                              return StatCard(
                                label: 'Available',
                                value: '$available',
                                icon: FontAwesomeIcons.bookBookmark.data,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            GlassCard(
              child: ListTile(
                leading: Icon(
                  FontAwesomeIcons.bookOpen.data,
                  color: AppColors.roleLibrarian,
                ),
                title: const Text('Issue / Return'),
                subtitle: const Text('Scan barcode to process'),
                trailing: const Icon(FontAwesomeIcons.qrcode.data),
                onTap: () => context.go('/librarian/issue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
