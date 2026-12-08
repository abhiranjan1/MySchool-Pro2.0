import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class AccountantDashboard extends ConsumerWidget {
  const AccountantDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accountant'),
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
      body: feesAsync.when(
        loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
        error: (error, _) => EmptyState(
          icon: FontAwesomeIcons.circleExclamation.data,
          title: 'Could not load fee records',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(feeListProvider.notifier).refresh(),
        ),
        data: (fees) {
          final collected = fees.fold<double>(0, (sum, f) => sum + f.paidAmount);
          final outstanding = fees
              .where((f) => !f.isFullyPaid)
              .fold<double>(0, (sum, f) => sum + f.balance);
          final overdueCount =
              fees.where((f) => f.status == FeeStatus.overdue).length;
          final receiptCount =
              fees.where((f) => f.receiptNumber != null).length;

          return RefreshIndicator(
            onRefresh: () => ref.read(feeListProvider.notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  StatCard(
                    label: 'Collected',
                    value: '₹${collected.toStringAsFixed(0)}',
                    icon: FontAwesomeIcons.moneyBillWave.data,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Outstanding',
                          value: '₹${outstanding.toStringAsFixed(0)}',
                          icon: FontAwesomeIcons.hourglassHalf.data,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Receipts',
                          value: '$receiptCount',
                          icon: FontAwesomeIcons.fileInvoice.data,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  GlassCard(
                    child: ListTile(
                      leading: Icon(
                        FontAwesomeIcons.wallet.data,
                        color: AppColors.roleAccountant,
                      ),
                      title: const Text('Fee reconciliation'),
                      subtitle: Text(
                        '$overdueCount overdue · ${fees.length} total records',
                      ),
                      trailing: const Icon(FontAwesomeIcons.chevronRight.data),
                      onTap: () => context.go('/accountant/collection'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
