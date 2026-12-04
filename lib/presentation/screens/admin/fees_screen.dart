import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

class FeesScreen extends ConsumerWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);
    final studentsAsync = ref.watch(studentListProvider);
    final namesById = {
      for (final student in studentsAsync.valueOrNull ?? [])
        student.id: student.fullName,
    };

    return feesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load fees',
        message: error.toString(),
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(feeListProvider.notifier).refresh(),
      ),
      data: (fees) {
        final collected = fees.fold<double>(0, (sum, f) => sum + f.paidAmount);
        final pending = fees
            .where(
              (f) => f.status != FeeStatus.paid && f.status != FeeStatus.waived,
            )
            .fold<double>(0, (sum, f) => sum + f.balance);
        final overdue = fees
            .where((f) => f.status == FeeStatus.overdue)
            .fold<double>(0, (sum, f) => sum + f.balance);

        final summary = [
          ('Collected', _currencyFormat.format(collected), AppColors.success),
          ('Pending', _currencyFormat.format(pending), AppColors.warning),
          ('Overdue', _currencyFormat.format(overdue), AppColors.error),
        ];

        return RefreshIndicator(
          onRefresh: () => ref.read(feeListProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: summary
                    .map(
                      (r) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GlassCard(
                            child: Column(
                              children: [
                                Text(
                                  r.$2,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: r.$3,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  r.$1,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Fee Records',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (fees.isEmpty)
                const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No fee records yet',
                )
              else
                ...fees.map((fee) {
                  final statusColor = switch (fee.status) {
                    FeeStatus.paid => AppColors.success,
                    FeeStatus.overdue => AppColors.error,
                    FeeStatus.waived => AppColors.secondary,
                    FeeStatus.partial || FeeStatus.pending => AppColors.warning,
                  };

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
                                namesById[fee.studentId] ?? 'Student',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                fee.feeType,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          _currencyFormat.format(fee.amount),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 12),
                        Chip(
                          label: Text(
                            fee.status.name.capitalize(),
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: statusColor.withValues(alpha: 0.15),
                          labelStyle: TextStyle(color: statusColor),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
