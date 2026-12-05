import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/domain/entities/staff_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/staff_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:edu_connect/presentation/screens/admin/module_placeholder_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// NOTE: this class is unused — app_router.dart imports this file with
// `hide AccountantDashboard` and uses the real, provider-wired dashboard from
// accountant_dashboard.dart instead. Left in place untouched so the router's
// import statement keeps resolving.
class AccountantDashboard extends StatelessWidget {
  const AccountantDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StatCard(
            label: 'Collected Today',
            value: '₹1,24,500',
            icon: Icons.payments,
            trend: '+12% vs yesterday',
          ),
          const SizedBox(height: 12),
          const Row(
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
          const SizedBox(height: 24),
          Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(context, 'Collect Fee', '/accountant/collection'),
              _chip(context, 'Add Expense', '/accountant/expenses'),
              _chip(context, 'Generate Invoice', '/accountant/invoices'),
              _chip(context, 'Run Payroll', '/accountant/payroll'),
              _chip(context, 'GST Report', '/accountant/gst'),
              _chip(context, 'Export Data', '/accountant/export'),
            ],
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: ListTile(
              leading: Icon(
                Icons.account_balance_wallet,
                color: AppColors.roleAccountant,
              ),
              title: const Text('Fee reconciliation'),
              subtitle: const Text('124 transactions pending review'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/accountant/collection'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, String path) {
    return ActionChip(label: Text(label), onPressed: () => context.go(path));
  }
}

String _statusLabel(FeeStatus status) => switch (status) {
      FeeStatus.pending => 'Pending',
      FeeStatus.partial => 'Partial',
      FeeStatus.paid => 'Paid',
      FeeStatus.overdue => 'Overdue',
      FeeStatus.waived => 'Waived',
    };

Color _statusColor(FeeStatus status) => switch (status) {
      FeeStatus.paid => AppColors.success,
      FeeStatus.waived => AppColors.info,
      FeeStatus.partial => AppColors.warning,
      FeeStatus.overdue => AppColors.error,
      FeeStatus.pending => AppColors.warning,
    };

/// Real student name for a fee record, falling back to its studentId when
/// the roster hasn't loaded yet (keeps the UI usable instead of blocking on
/// a second async source before anything renders).
String _studentName(List<StudentEntity> students, String studentId) {
  for (final s in students) {
    if (s.id == studentId) return s.fullName;
  }
  return studentId;
}

// ---------------------------------------------------------------------------
// Fee Collection
// ---------------------------------------------------------------------------

class FeeCollectionScreen extends ConsumerWidget {
  const FeeCollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);
    final studentsAsync = ref.watch(studentListProvider);

    return feesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load fees',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(feeListProvider.notifier).refresh(),
      ),
      data: (fees) {
        final due = fees.where((f) => !f.isFullyPaid).toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
        final students = studentsAsync.valueOrNull ?? const <StudentEntity>[];

        if (due.isEmpty) {
          return const EmptyState(
            icon: Icons.task_alt,
            title: 'All fees collected',
            message: 'No pending balances right now.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(feeListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: due.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final fee = due[index];
              return GlassCard(
                child: ListTile(
                  title: Text(_studentName(students, fee.studentId)),
                  subtitle: Text(
                    '${fee.feeType} · Due ${fee.dueDate.day}/${fee.dueDate.month}/${fee.dueDate.year}',
                  ),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${fee.balance.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 32),
                        ),
                        onPressed: () async {
                          final repo = ref.read(feeRepositoryProvider);
                          final receipt =
                              'RCP-${DateTime.now().millisecondsSinceEpoch % 100000}';
                          await repo.recordPayment(
                            feeId: fee.id,
                            amount: fee.balance,
                            receiptNumber: receipt,
                          );
                          await ref.read(feeListProvider.notifier).refresh();
                          if (context.mounted) {
                            context.showSuccessSnackBar(
                              'Receipt #$receipt generated',
                            );
                          }
                        },
                        child: const Text('Collect'),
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

// ---------------------------------------------------------------------------
// Invoices (read-only ledger over every fee record)
// ---------------------------------------------------------------------------

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);
    final studentsAsync = ref.watch(studentListProvider);

    return feesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load invoices',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(feeListProvider.notifier).refresh(),
      ),
      data: (fees) {
        if (fees.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No invoices yet',
          );
        }
        final students = studentsAsync.valueOrNull ?? const <StudentEntity>[];

        return RefreshIndicator(
          onRefresh: () => ref.read(feeListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: fees.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final fee = fees[index];
              return GlassCard(
                child: ListTile(
                  title: Text(
                    '${fee.receiptNumber ?? fee.id} · ${_studentName(students, fee.studentId)}',
                  ),
                  subtitle: Text(
                    '${fee.feeType} · ${fee.academicYear}${fee.term != null ? ' · ${fee.term}' : ''}',
                  ),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${fee.amount.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Chip(
                        label: Text(
                          _statusLabel(fee.status),
                          style: const TextStyle(fontSize: 11),
                        ),
                        backgroundColor:
                            _statusColor(fee.status).withValues(alpha: 0.15),
                        labelStyle: TextStyle(color: _statusColor(fee.status)),
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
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

// ---------------------------------------------------------------------------
// Payroll (real staff roster; no backing payroll-amount entity exists, so
// this tracks a per-row "paid this month" toggle rather than inventing
// salary figures)
// ---------------------------------------------------------------------------

class SalaryPayrollScreen extends ConsumerStatefulWidget {
  const SalaryPayrollScreen({super.key});

  @override
  ConsumerState<SalaryPayrollScreen> createState() =>
      _SalaryPayrollScreenState();
}

class _SalaryPayrollScreenState extends ConsumerState<SalaryPayrollScreen> {
  final _paidThisMonth = <String>{};

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(staffListProvider);

    return staffAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load staff',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(staffListProvider.notifier).refresh(),
      ),
      data: (staff) {
        final paidCount = _paidThisMonth.length;

        return RefreshIndicator(
          onRefresh: () => ref.read(staffListProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              StatCard(
                label: 'Payroll Run',
                value: '$paidCount / ${staff.length} paid',
                icon: Icons.people,
                trend: '${staff.where((s) => s.isActive).length} active staff',
              ),
              const SizedBox(height: 16),
              ...staff.map((StaffEntity member) {
                final isPaid = _paidThisMonth.contains(member.id);
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(member.name),
                    subtitle: Text(
                      '${member.role} · ${member.department}'
                      '${member.isOnLeave ? ' · On leave' : ''}',
                    ),
                    trailing: FilterChip(
                      label: Text(isPaid ? 'Paid' : 'Mark Paid'),
                      selected: isPaid,
                      onSelected: (_) {
                        setState(() {
                          if (isPaid) {
                            _paidThisMonth.remove(member.id);
                          } else {
                            _paidThisMonth.add(member.id);
                          }
                        });
                      },
                    ),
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

// ---------------------------------------------------------------------------
// Expenses / Income / GST / Export — no backing entity or repository exists
// anywhere in this codebase for raw bookkeeping categories, so these stay as
// honest "coming in next phase" placeholders rather than more fake numbers.
// ---------------------------------------------------------------------------

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Expenses',
      description: 'Track and categorize school operating expenses.',
      icon: Icons.trending_down,
    );
  }
}

class IncomeScreen extends StatelessWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Income',
      description: 'Break down revenue by fee type and other sources.',
      icon: Icons.trending_up,
    );
  }
}

class GstReportsScreen extends StatelessWidget {
  const GstReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'GST Reports',
      description: 'Generate and file GSTR returns for the school.',
      icon: Icons.account_balance,
    );
  }
}

class ExportScreen extends StatelessWidget {
  const ExportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Export Data',
      description: 'Export fees, expenses, income and payroll as CSV/Excel/PDF.',
      icon: Icons.download,
    );
  }
}
