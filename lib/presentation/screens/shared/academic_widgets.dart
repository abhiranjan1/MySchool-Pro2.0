import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/services/payment_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/exam_result_entity.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/presentation/providers/exam_result_provider.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/timetable_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Resolves the signed-in user's linked [StudentEntity] (themselves if a
/// student, their child if a parent) before handing the id to [builder].
/// Shows a loading/empty state in between so callers can stay simple.
class MyStudentGate extends ConsumerWidget {
  const MyStudentGate({super.key, required this.builder});

  final Widget Function(BuildContext context, String studentId) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(myStudentProvider);

    return studentAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load profile',
        message: '$error',
        isError: true,
      ),
      data: (student) {
        if (student == null) {
          return const EmptyState(
            icon: Icons.person_off_outlined,
            title: 'No linked student record',
            message: 'This account is not linked to a student profile yet.',
          );
        }
        return builder(context, student.id);
      },
    );
  }
}

final _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

/// A single student's fee statement: outstanding/paid summary plus a list
/// of every fee record, newest due date first. Shared by the student "My
/// Fees" screen and the parent "Fee Payments" screen.
class FeeStatementView extends ConsumerWidget {
  const FeeStatementView({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(studentFeesProvider(studentId));

    return feesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load fee details',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () =>
            ref.read(studentFeesProvider(studentId).notifier).refresh(),
      ),
      data: (fees) {
        if (fees.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No fee records yet',
          );
        }

        final paid = fees.fold<double>(0, (sum, f) => sum + f.paidAmount);
        final due = fees
            .where(
              (f) => f.status != FeeStatus.paid && f.status != FeeStatus.waived,
            )
            .fold<double>(0, (sum, f) => sum + f.balance);

        return RefreshIndicator(
          onRefresh: () =>
              ref.read(studentFeesProvider(studentId).notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryTile(
                      label: 'Paid',
                      value: _currencyFormat.format(paid),
                      icon: Icons.check_circle_outline,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryTile(
                      label: 'Due',
                      value: _currencyFormat.format(due),
                      icon: Icons.schedule,
                      color: due > 0 ? AppColors.warning : AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Fee Statement',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...fees.map((fee) => _FeeTile(fee: fee, studentId: studentId)),
            ],
          ),
        );
      },
    );
  }
}

class _FeeTile extends ConsumerStatefulWidget {
  const _FeeTile({required this.fee, required this.studentId});

  final FeeEntity fee;
  final String studentId;

  @override
  ConsumerState<_FeeTile> createState() => _FeeTileState();
}

class _FeeTileState extends ConsumerState<_FeeTile> {
  bool _paying = false;

  Future<void> _payNow() async {
    final fee = widget.fee;
    setState(() => _paying = true);
    try {
      if (AppConstants.useDemoMode) {
        await _payDemo(fee);
      } else {
        await _payVerified(fee);
      }
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  /// Demo mode: no backend exists to verify against, so this stays the
  /// original client-trusts-itself flow — acceptable here only because
  /// demo mode never touches real money or a real fee ledger.
  Future<void> _payDemo(FeeEntity fee) async {
    final result = await PaymentService.instance.checkout(
      amountInRupees: fee.balance,
      description: '${fee.feeType} (${fee.academicYear})',
    );
    if (!mounted) return;

    if (result.isSuccess) {
      final feeRepo = ref.read(feeRepositoryProvider);
      await feeRepo.recordPayment(
        feeId: fee.id,
        amount: fee.balance,
        receiptNumber: 'RZP-${result.paymentId}',
      );
      ref.invalidate(studentFeesProvider(widget.studentId));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Payment successful')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Payment was not completed')),
      );
    }
  }

  /// Real mode: creates a Razorpay Order server-side first (so the amount
  /// can't be tampered with), opens Checkout against that order, then
  /// verifies the resulting signature server-side before the fee is ever
  /// marked paid — the Cloud Function itself updates Firestore, so there
  /// is no `feeRepo.recordPayment` call on this path at all; the client
  /// only ever reports what the (already-verified) new status is.
  Future<void> _payVerified(FeeEntity fee) async {
    try {
      final order = await CloudFunctionsService.instance.createRazorpayOrder(
        feeId: fee.id,
        amountInRupees: fee.balance,
      );

      final result = await PaymentService.instance.checkout(
        amountInRupees: fee.balance,
        description: '${fee.feeType} (${fee.academicYear})',
        orderId: order.orderId,
        keyId: order.keyId,
      );
      if (!mounted) return;

      if (!result.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message ?? 'Payment was not completed'),
          ),
        );
        return;
      }

      if (result.orderId == null ||
          result.signature == null ||
          result.paymentId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Payment completed but could not be verified — contact the '
              'school office with your payment ID before retrying.',
            ),
          ),
        );
        return;
      }

      await CloudFunctionsService.instance.verifyRazorpayPayment(
        feeId: fee.id,
        razorpayOrderId: result.orderId!,
        razorpayPaymentId: result.paymentId!,
        razorpaySignature: result.signature!,
      );

      ref.invalidate(studentFeesProvider(widget.studentId));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Payment successful')));
    } on CloudFunctionsUnavailable catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fee = widget.fee;
    final statusColor = switch (fee.status) {
      FeeStatus.paid => AppColors.success,
      FeeStatus.overdue => AppColors.error,
      FeeStatus.waived => AppColors.secondary,
      FeeStatus.partial || FeeStatus.pending => AppColors.warning,
    };
    final dueLabel = DateFormat('d MMM yyyy').format(fee.dueDate);
    final canPay =
        fee.status != FeeStatus.paid &&
        fee.status != FeeStatus.waived &&
        fee.balance > 0;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fee.feeType,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      fee.status == FeeStatus.paid
                          ? 'Paid on ${fee.paidAt != null ? DateFormat('d MMM yyyy').format(fee.paidAt!) : dueLabel}'
                          : 'Due $dueLabel',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _currencyFormat.format(fee.amount),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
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
            ],
          ),
          if (canPay) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: _paying ? null : _payNow,
                icon: _paying
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.payment, size: 18),
                label: Text('Pay ${_currencyFormat.format(fee.balance)}'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 15,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// A student's published report card: per-subject marks, percentage and an
/// overall average. Shared by the student "Results" screen and the parent
/// "Academic Results" screen.
class ReportCardView extends ConsumerWidget {
  const ReportCardView({super.key, required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(studentExamResultsProvider(studentId));

    return resultsAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load results',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () =>
            ref.read(studentExamResultsProvider(studentId).notifier).refresh(),
      ),
      data: (results) {
        if (results.isEmpty) {
          return const EmptyState(
            icon: Icons.emoji_events_outlined,
            title: 'No results published yet',
            message: 'Report cards appear here once a teacher publishes them.',
          );
        }

        final average =
            results.fold<double>(0, (sum, r) => sum + r.percentage) /
            results.length;

        return RefreshIndicator(
          onRefresh: () => ref
              .read(studentExamResultsProvider(studentId).notifier)
              .refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryTile(
                      label: 'Average',
                      value: '${average.toStringAsFixed(0)}%',
                      icon: Icons.grade,
                      color: average >= 35
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryTile(
                      label: 'Subjects',
                      value: '${results.length}',
                      icon: Icons.menu_book,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Report Card',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...results.map((result) => _ResultTile(result: result)),
            ],
          ),
        );
      },
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result});

  final ExamResultEntity result;

  @override
  Widget build(BuildContext context) {
    final color = result.isPass ? AppColors.success : AppColors.error;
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
                  result.subject,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${result.marksObtained.toStringAsFixed(0)} / ${result.totalMarks.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (result.grade != null) ...[
            Chip(
              label: Text(result.grade!, style: const TextStyle(fontSize: 11)),
              backgroundColor: color.withValues(alpha: 0.15),
              labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 8),
          ],
          Text(
            '${result.percentage.toStringAsFixed(0)}%',
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

/// A read-only weekly timetable grid for one class/section.
class WeeklyTimetableView extends ConsumerWidget {
  const WeeklyTimetableView({
    super.key,
    required this.classId,
    required this.sectionId,
  });

  final String classId;
  final String sectionId;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(
      classTimetableProvider((classId, sectionId)),
    );

    return entriesAsync.when(
      loading: () => const ShimmerList(itemCount: 6),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load timetable',
        message: '$err',
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return const EmptyState(
            icon: Icons.schedule,
            title: 'No timetable yet',
            message: 'Your class schedule has not been set up yet.',
          );
        }
        final periods = entries.map((e) => e.period).toSet().toList()..sort();
        String subjectFor(int day, int period) {
          final matches = entries.where(
            (e) => e.day == day && e.period == period,
          );
          return matches.isEmpty ? '—' : matches.first.subject;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              child: Table(
                defaultColumnWidth: const FixedColumnWidth(72),
                border: TableBorder.all(
                  color: AppColors.lightOutline,
                  width: 0.5,
                ),
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                    ),
                    children: [
                      const _Cell(text: '', bold: true),
                      ..._days.map((d) => _Cell(text: d, bold: true)),
                    ],
                  ),
                  for (final p in periods)
                    TableRow(
                      children: [
                        _Cell(text: 'P$p', bold: true),
                        for (var d = 0; d < _days.length; d++)
                          _Cell(text: subjectFor(d, p)),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.text, this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: bold ? AppColors.primary : null,
        ),
      ),
    );
  }
}
