import 'package:edu_connect/core/services/csv_export.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/expense_entity.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/domain/entities/staff_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/expense_provider.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/staff_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
          StatCard(
            label: 'Collected Today',
            value: '₹1,24,500',
            icon: FontAwesomeIcons.moneyBillWave.data,
            trend: '+12% vs yesterday',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Pending',
                  value: '₹8.4L',
                  icon: FontAwesomeIcons.hourglassHalf.data,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Receipts',
                  value: '48',
                  icon: FontAwesomeIcons.fileInvoice.data,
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
                FontAwesomeIcons.wallet.data,
                color: AppColors.roleAccountant,
              ),
              title: const Text('Fee reconciliation'),
              subtitle: const Text('124 transactions pending review'),
              trailing: Icon(FontAwesomeIcons.chevronRight.data),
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

class FeeCollectionScreen extends ConsumerStatefulWidget {
  const FeeCollectionScreen({super.key});

  @override
  ConsumerState<FeeCollectionScreen> createState() =>
      _FeeCollectionScreenState();
}

class _FeeCollectionScreenState extends ConsumerState<FeeCollectionScreen> {
  // Tracks fee ids currently mid-collection so the "Collect" button for
  // that specific row is disabled while its payment is in flight.
  //
  // Without this, tapping "Collect" twice in quick succession (easy on a
  // laggy connection) fires recordPayment() twice before either await
  // resolves; the repository now guards the actual write with a Firestore
  // transaction (see FeeRepositoryImpl.recordPayment), but a double tap
  // would still submit two transactions - the second resolved against
  // whatever the first already committed - which for a "pay full balance"
  // button would charge more than once. Disabling the button for that row
  // while a collection is pending prevents the double submission at the
  // source.
  final _collectingFeeIds = <String>{};

  Future<void> _collect(FeeEntity fee) async {
    setState(() => _collectingFeeIds.add(fee.id));
    try {
      final repo = ref.read(feeRepositoryProvider);
      final receipt = 'RCP-${DateTime.now().millisecondsSinceEpoch % 100000}';
      await repo.recordPayment(
        feeId: fee.id,
        amount: fee.balance,
        receiptNumber: receipt,
      );
      await ref.read(feeListProvider.notifier).refresh();
      if (mounted) {
        context.showSuccessSnackBar('Receipt #$receipt generated');
      }
    } catch (error) {
      if (mounted) {
        context.showErrorSnackBar('Could not record payment: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _collectingFeeIds.remove(fee.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final feesAsync = ref.watch(feeListProvider);
    final studentsAsync = ref.watch(studentListProvider);

    return feesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: FontAwesomeIcons.circleExclamation.data,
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
          return EmptyState(
            icon: FontAwesomeIcons.circleCheck.data,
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
              final isCollecting = _collectingFeeIds.contains(fee.id);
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
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: isCollecting ? null : () => _collect(fee),
                        child: isCollecting
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Collect'),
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
        icon: FontAwesomeIcons.circleExclamation.data,
        title: 'Could not load invoices',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(feeListProvider.notifier).refresh(),
      ),
      data: (fees) {
        if (fees.isEmpty) {
          return EmptyState(
            icon: FontAwesomeIcons.fileInvoice.data,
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
                  trailing: FittedBox(
                    // A fixed-height ListTile caps trailing's height at 56
                    // regardless of its content, so stacking two widgets
                    // (amount + status chip) here can overflow by a few
                    // pixels depending on the platform's font metrics.
                    // FittedBox scales the whole column down just enough to
                    // always fit the available box instead of relying on
                    // exact padding/line-height arithmetic staying under the
                    // limit on every platform.
                    fit: BoxFit.scaleDown,
                    child: Column(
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
                          labelStyle:
                              TextStyle(color: _statusColor(fee.status)),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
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
        icon: FontAwesomeIcons.circleExclamation.data,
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
                icon: FontAwesomeIcons.users.data,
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
// Expenses — real ExpenseEntity-backed bookkeeping (categories, amounts,
// paid-to, description) via expenseListProvider.
// ---------------------------------------------------------------------------

IconData _expenseCategoryIcon(String category) => switch (category) {
      'Utilities' => FontAwesomeIcons.bolt.data,
      'Maintenance' => FontAwesomeIcons.wrench.data,
      'Supplies' => FontAwesomeIcons.boxesStacked.data,
      'Rent' => FontAwesomeIcons.house.data,
      'Salaries' => FontAwesomeIcons.idBadge.data,
      _ => FontAwesomeIcons.fileInvoice.data,
    };

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  static const _categories = [
    'Utilities',
    'Maintenance',
    'Supplies',
    'Rent',
    'Salaries',
    'Other',
  ];

  Future<void> _openAddOrEditExpenseDialog(
    BuildContext context,
    WidgetRef ref, {
    ExpenseEntity? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    String category = existing?.category ?? _categories.first;
    final amountController = TextEditingController(
      text: existing == null ? '' : existing.amount.toStringAsFixed(2),
    );
    final paidToController = TextEditingController(text: existing?.paidTo ?? '');
    final descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    DateTime date = existing?.date ?? DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: Text(existing == null ? 'Add Expense' : 'Edit Expense'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: _categories
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => category = v ?? category),
                      ),
                      TextFormField(
                        controller: amountController,
                        decoration: const InputDecoration(labelText: 'Amount (₹)'),
                        keyboardType: TextInputType.number,
                        validator: (v) => (v == null || double.tryParse(v) == null)
                            ? 'Enter a valid amount'
                            : null,
                      ),
                      TextFormField(
                        controller: paidToController,
                        decoration: const InputDecoration(labelText: 'Paid to'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      TextFormField(
                        controller: descriptionController,
                        decoration: const InputDecoration(labelText: 'Description'),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Date: ${date.day}/${date.month}/${date.year}',
                        ),
                        trailing: Icon(FontAwesomeIcons.calendarDays.data),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: dialogContext,
                            initialDate: date,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) setState(() => date = picked);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final amount = double.parse(amountController.text.trim());
                    final paidTo = paidToController.text.trim();
                    final description = descriptionController.text.trim();
                    if (existing == null) {
                      final expense = ExpenseEntity(
                        id: 'expense_${DateTime.now().microsecondsSinceEpoch}',
                        schoolId: ref.read(currentSchoolIdProvider),
                        category: category,
                        amount: amount,
                        date: date,
                        paidTo: paidTo,
                        recordedBy:
                            ref.read(currentUserProvider)?.id ?? 'accountant',
                        description: description,
                      );
                      await ref
                          .read(expenseListProvider.notifier)
                          .addExpense(expense);
                    } else {
                      await ref.read(expenseListProvider.notifier).editExpense(
                            existing.copyWith(
                              category: category,
                              amount: amount,
                              date: date,
                              paidTo: paidTo,
                              description: description,
                            ),
                          );
                    }
                    if (dialogContext.mounted) Navigator.pop(dialogContext);
                  },
                  child: Text(existing == null ? 'Save' : 'Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ExpenseEntity expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this expense?'),
        content: Text(
          '${expense.category} · ₹${expense.amount.toStringAsFixed(0)} to ${expense.paidTo} will be removed.',
        ),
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
      await ref.read(expenseListProvider.notifier).deleteExpense(expense.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expenseListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddOrEditExpenseDialog(context, ref),
        icon: Icon(FontAwesomeIcons.plus.data),
        label: const Text('Add Expense'),
      ),
      body: expensesAsync.when(
        loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
        error: (error, _) => EmptyState(
          icon: FontAwesomeIcons.circleExclamation.data,
          title: 'Could not load expenses',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(expenseListProvider.notifier).refresh(),
        ),
        data: (expenses) {
          final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);
          final byCategory = <String, double>{};
          for (final e in expenses) {
            byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
          }
          final sorted = [...expenses]..sort((a, b) => b.date.compareTo(a.date));

          return RefreshIndicator(
            onRefresh: () => ref.read(expenseListProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StatCard(
                  label: 'Total Expenses',
                  value: '₹${total.toStringAsFixed(0)}',
                  icon: FontAwesomeIcons.arrowTrendDown.data,
                ),
                const SizedBox(height: 16),
                if (byCategory.isNotEmpty) ...[
                  Text('By Category', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  GlassCard(
                    child: Column(
                      children: byCategory.entries
                          .map(
                            (entry) => ListTile(
                              dense: true,
                              leading: Icon(_expenseCategoryIcon(entry.key)),
                              title: Text(entry.key),
                              trailing: Text('₹${entry.value.toStringAsFixed(0)}'),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (sorted.isEmpty)
                  EmptyState(
                    icon: FontAwesomeIcons.fileInvoice.data,
                    title: 'No expenses recorded yet',
                  )
                else
                  Text(
                    'Tap an expense to edit it, or use the delete icon to remove it.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (sorted.isNotEmpty) const SizedBox(height: 8),
                ...sorted.map(
                  (e) => GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      onTap: () =>
                          _openAddOrEditExpenseDialog(context, ref, existing: e),
                      leading: Icon(_expenseCategoryIcon(e.category)),
                      title: Text('${e.category} · ${e.paidTo}'),
                      subtitle: Text(
                        '${(e.description == null || e.description!.isEmpty) ? 'No description' : e.description} · '
                        '${e.date.day}/${e.date.month}/${e.date.year}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '₹${e.amount.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            tooltip: 'Delete',
                            onPressed: () => _confirmDelete(context, ref, e),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Income — derived purely from real FeeEntity data (paidAmount/balance/
// feeType); no fabricated numbers.
// ---------------------------------------------------------------------------

class IncomeScreen extends ConsumerWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);

    return feesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: FontAwesomeIcons.circleExclamation.data,
        title: 'Could not load income data',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(feeListProvider.notifier).refresh(),
      ),
      data: (fees) {
        final totalCollected = fees.fold<double>(0, (sum, f) => sum + f.paidAmount);
        final totalPending = fees.fold<double>(0, (sum, f) => sum + f.balance);
        final byType = <String, double>{};
        for (final f in fees) {
          byType[f.feeType] = (byType[f.feeType] ?? 0) + f.paidAmount;
        }
        final maxByType = byType.values.isEmpty
            ? 1.0
            : byType.values.reduce((a, b) => a > b ? a : b);

        return RefreshIndicator(
          onRefresh: () => ref.read(feeListProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Collected',
                      value: '₹${totalCollected.toStringAsFixed(0)}',
                      icon: FontAwesomeIcons.arrowTrendUp.data,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Pending',
                      value: '₹${totalPending.toStringAsFixed(0)}',
                      icon: FontAwesomeIcons.hourglassHalf.data,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (byType.isNotEmpty) ...[
                Text('By Fee Type', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                GlassCard(
                  child: Column(
                    children: byType.entries
                        .map(
                          (entry) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(entry.key),
                                    Text('₹${entry.value.toStringAsFixed(0)}'),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: entry.value / maxByType,
                                    minHeight: 6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ] else
                EmptyState(
                  icon: FontAwesomeIcons.arrowTrendUp.data,
                  title: 'No income recorded yet',
                ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// GST Reports — illustrative summary computed from real fee collections at a
// flat configurable rate; clearly labeled as illustrative since no real GST
// filing integration exists.
// ---------------------------------------------------------------------------

class GstReportsScreen extends ConsumerWidget {
  const GstReportsScreen({super.key});

  static const double _gstRatePercent = 18;

  Widget _gstRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text('₹${amount.toStringAsFixed(0)}'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);

    return feesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: FontAwesomeIcons.circleExclamation.data,
        title: 'Could not load fee data',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(feeListProvider.notifier).refresh(),
      ),
      data: (fees) {
        final taxableTurnover = fees.fold<double>(0, (sum, f) => sum + f.paidAmount);
        final gstAmount = taxableTurnover * _gstRatePercent / 100;
        final cgst = gstAmount / 2;
        final sgst = gstAmount / 2;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.circleInfo.data, color: AppColors.info),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'GST Summary (illustrative) — computed from recorded fee '
                        'collections at a flat rate; not a filed return.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Taxable Turnover',
                    value: '₹${taxableTurnover.toStringAsFixed(0)}',
                    icon: FontAwesomeIcons.buildingColumns.data,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'GST Payable',
                    value: '₹${gstAmount.toStringAsFixed(0)}',
                    icon: FontAwesomeIcons.fileInvoice.data,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Breakdown', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GlassCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    _gstRow('CGST (9%)', cgst),
                    const Divider(height: 1),
                    _gstRow('SGST (9%)', sgst),
                    const Divider(height: 1),
                    _gstRow('Total GST', gstAmount),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Export — real CSV export of fees + expenses, saved via csv_export.dart
// (a file on mobile, a browser download on web).
// ---------------------------------------------------------------------------

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _exporting = false;
  String? _lastExportPath;

  String _csvField(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<void> _export({
    required List<FeeEntity> fees,
    required List<ExpenseEntity> expenses,
  }) async {
    setState(() => _exporting = true);
    try {
      final buffer = StringBuffer();
      buffer.writeln('Section,Date,Category/FeeType,Party,Amount,Status');
      for (final f in fees) {
        buffer.writeln([
          'Fee',
          '${f.dueDate.day}/${f.dueDate.month}/${f.dueDate.year}',
          _csvField(f.feeType),
          _csvField(f.studentId),
          f.paidAmount.toStringAsFixed(2),
          _statusLabel(f.status),
        ].join(','));
      }
      for (final e in expenses) {
        buffer.writeln([
          'Expense',
          '${e.date.day}/${e.date.month}/${e.date.year}',
          _csvField(e.category),
          _csvField(e.paidTo),
          e.amount.toStringAsFixed(2),
          '',
        ].join(','));
      }

      final fileName = 'school_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      final result = await saveCsvExport(
        csvContent: buffer.toString(),
        fileName: fileName,
      );

      if (mounted) {
        setState(() => _lastExportPath = result);
        context.showSuccessSnackBar(result);
      }
    } catch (error) {
      if (mounted) {
        context.showErrorSnackBar('Export failed: $error');
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final feesAsync = ref.watch(feeListProvider);
    final expensesAsync = ref.watch(expenseListProvider);
    final loading = feesAsync.isLoading || expensesAsync.isLoading;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        EmptyState(
          icon: FontAwesomeIcons.fileArrowDown.data,
          title: 'Export school data',
          message: 'Combines fee collections and expenses into one CSV file '
              'saved to the app\'s documents folder.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: (_exporting || loading)
              ? null
              : () => _export(
                    fees: feesAsync.valueOrNull ?? const [],
                    expenses: expensesAsync.valueOrNull ?? const [],
                  ),
          icon: _exporting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(FontAwesomeIcons.fileArrowDown.data),
          label: Text(_exporting ? 'Exporting…' : 'Export as CSV'),
        ),
        if (_lastExportPath != null) ...[
          const SizedBox(height: 16),
          GlassCard(
            child: ListTile(
              leading: Icon(FontAwesomeIcons.fileLines.data),
              title: const Text('Last export'),
              subtitle: Text(_lastExportPath!),
              trailing: IconButton(
                icon: Icon(FontAwesomeIcons.copy.data),
                tooltip: 'Copy path',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _lastExportPath!));
                  context.showSuccessSnackBar('Path copied');
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}
