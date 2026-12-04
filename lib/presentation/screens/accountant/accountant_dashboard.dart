import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AccountantDashboard extends ConsumerWidget {
  const AccountantDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accountant'),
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
              label: 'Collected Today',
              value: '₹1,24,500',
              icon: Icons.payments,
              trend: '+12% vs yesterday',
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Pending',
                    value: '₹8.4L',
                    icon: Icons.pending,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Receipts',
                    value: '48',
                    icon: Icons.receipt,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            GlassCard(
              child: ListTile(
                leading: Icon(
                  Icons.account_balance_wallet,
                  color: AppColors.roleAccountant,
                ),
                title: const Text('Fee reconciliation'),
                subtitle: const Text('124 transactions pending review'),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
