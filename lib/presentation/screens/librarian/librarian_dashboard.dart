import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LibrarianDashboard extends ConsumerWidget {
  const LibrarianDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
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
            const StatCard(
              label: 'Books Issued',
              value: '342',
              icon: Icons.menu_book,
            ),
            SizedBox(height: 12),
            Row(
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
            SizedBox(height: 24),
            GlassCard(
              child: ListTile(
                leading: Icon(
                  Icons.local_library,
                  color: AppColors.roleLibrarian,
                ),
                title: const Text('Issue / Return'),
                subtitle: const Text('Scan barcode to process'),
                trailing: const Icon(Icons.qr_code_scanner),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
