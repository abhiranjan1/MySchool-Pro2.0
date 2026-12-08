import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:edu_connect/presentation/providers/exam_result_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

final _currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

class ParentDashboard extends ConsumerWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(myStudentProvider);

    return studentAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: FontAwesomeIcons.circleExclamation.data,
        title: 'Could not load your child\'s profile',
        message: '$error',
        isError: true,
      ),
      data: (student) {
        if (student == null) {
          return const EmptyState(
            icon: FontAwesomeIcons.userXmark.data,
            title: 'No linked student record',
            message: 'This account is not linked to a student profile yet.',
          );
        }

        final attendanceAsync =
            ref.watch(studentAttendanceProvider(student.id));
        final feesAsync = ref.watch(studentFeesProvider(student.id));
        final resultsAsync = ref.watch(studentExamResultsProvider(student.id));
        final homeworkAsync = ref.watch(homeworkListProvider);

        final attendanceValue = attendanceAsync.maybeWhen(
          data: (records) {
            if (records.isEmpty) return '—';
            final present = records
                .where(
                  (r) =>
                      r.status == AttendanceStatus.present ||
                      r.status == AttendanceStatus.late ||
                      r.status == AttendanceStatus.halfDay,
                )
                .length;
            return '${(present / records.length * 100).round()}%';
          },
          orElse: () => '—',
        );

        final feesValue = feesAsync.maybeWhen(
          data: (fees) {
            final due = fees.fold<double>(0, (sum, f) => sum + f.balance);
            return due <= 0 ? 'All paid' : _currencyFormat.format(due);
          },
          orElse: () => '—',
        );

        final resultsValue = resultsAsync.maybeWhen(
          data: (results) {
            if (results.isEmpty) return '—';
            final avg =
                results.fold<double>(0, (sum, r) => sum + r.percentage) /
                    results.length;
            return '${avg.toStringAsFixed(0)}%';
          },
          orElse: () => '—',
        );

        final homeworkValue = homeworkAsync.maybeWhen(
          data: (items) => items
              .where((h) => h.status == HomeworkStatus.active)
              .length
              .toString(),
          orElse: () => '—',
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor:
                          AppColors.roleParent.withValues(alpha: 0.15),
                      child: const Icon(
                        FontAwesomeIcons.child.data,
                        color: AppColors.roleParent,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Class ${student.classId.split('_').last} · '
                            'Section ${student.sectionId.split('_').last.toUpperCase()}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Attendance',
                      value: attendanceValue,
                      icon: FontAwesomeIcons.clipboardCheck.data,
                      onTap: () => context.go('/parent/attendance'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Fees Due',
                      value: feesValue,
                      icon: FontAwesomeIcons.moneyBillWave.data,
                      onTap: () => context.go('/parent/fees'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Avg. marks',
                      value: resultsValue,
                      icon: FontAwesomeIcons.award.data,
                      onTap: () => context.go('/parent/results'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Pending homework',
                      value: homeworkValue,
                      icon: FontAwesomeIcons.clipboardList.data,
                      onTap: () => context.go('/parent/homework'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Quick Links', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Pay Fees'),
                    onPressed: () => context.go('/parent/fees'),
                  ),
                  ActionChip(
                    label: const Text('Track Bus'),
                    onPressed: () => context.go('/parent/bus'),
                  ),
                  ActionChip(
                    label: const Text('View Results'),
                    onPressed: () => context.go('/parent/results'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
