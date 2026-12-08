import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/exam_result_provider.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(myStudentProvider);

    return studentAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: FontAwesomeIcons.circleExclamation.data,
        title: 'Could not load your profile',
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
        return _DashboardBody(student: student);
      },
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.student});

  final StudentEntity student;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(studentAttendanceProvider(student.id));
    final homeworkAsync = ref.watch(homeworkListProvider);
    final feesAsync = ref.watch(studentFeesProvider(student.id));
    final resultsAsync = ref.watch(studentExamResultsProvider(student.id));

    final attendancePct = attendanceAsync.maybeWhen(
      data: (records) {
        if (records.isEmpty) return null;
        final presentLike = records
            .where((r) =>
                r.status.name == 'present' ||
                r.status.name == 'late' ||
                r.status.name == 'halfDay')
            .length;
        return (presentLike / records.length) * 100;
      },
      orElse: () => null,
    );

    final pendingHomework = homeworkAsync.maybeWhen(
      data: (items) =>
          items.where((h) => h.status == HomeworkStatus.active).length,
      orElse: () => null,
    );

    final feeBalance = feesAsync.maybeWhen(
      data: (fees) => fees
          .where((f) => f.status != FeeStatus.paid && f.status != FeeStatus.waived)
          .fold<double>(0, (sum, f) => sum + f.balance),
      orElse: () => null,
    );

    final avgScore = resultsAsync.maybeWhen(
      data: (results) {
        if (results.isEmpty) return null;
        final total = results.fold<double>(0, (sum, r) => sum + r.percentage);
        return total / results.length;
      },
      orElse: () => null,
    );

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          ref.read(studentAttendanceProvider(student.id).notifier).refresh(),
          ref.read(homeworkListProvider.notifier).refresh(),
          ref.read(studentFeesProvider(student.id).notifier).refresh(),
          ref.read(studentExamResultsProvider(student.id).notifier).refresh(),
        ]);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary,
                    child: Icon(FontAwesomeIcons.userGraduate.data, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${student.fullName.split(' ').first}!',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'Roll ${student.rollNumber ?? '—'}',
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
                    value: attendancePct == null
                        ? '—'
                        : '${attendancePct.toStringAsFixed(0)}%',
                    icon: FontAwesomeIcons.clipboardCheck.data,
                    onTap: () => context.go('/student/attendance'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Avg. Score',
                    value: avgScore == null
                        ? '—'
                        : '${avgScore.toStringAsFixed(0)}%',
                    icon: FontAwesomeIcons.award.data,
                    onTap: () => context.go('/student/results'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Pending Homework',
                    value: pendingHomework == null ? '—' : '$pendingHomework',
                    icon: FontAwesomeIcons.clipboardList.data,
                    onTap: () => context.go('/student/homework'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Fee Balance',
                    value: feeBalance == null
                        ? '—'
                        : '₹${feeBalance.toStringAsFixed(0)}',
                    icon: FontAwesomeIcons.wallet.data,
                    iconColor:
                        (feeBalance ?? 0) > 0 ? AppColors.warning : AppColors.success,
                    onTap: () => context.go('/student/fees'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Shortcuts', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(FontAwesomeIcons.calendarDays.data, color: AppColors.primary),
                title: const Text('View timetable'),
                trailing: const Icon(FontAwesomeIcons.chevronRight.data),
                onTap: () => context.go('/student/timetable'),
              ),
            ),
            GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(FontAwesomeIcons.bullhorn.data, color: AppColors.primary),
                title: const Text('School notices'),
                trailing: const Icon(FontAwesomeIcons.chevronRight.data),
                onTap: () => context.go('/student/notices'),
              ),
            ),
            GlassCard(
              child: ListTile(
                leading: const Icon(FontAwesomeIcons.umbrellaBeach.data, color: AppColors.primary),
                title: const Text('Apply for leave'),
                trailing: const Icon(FontAwesomeIcons.chevronRight.data),
                onTap: () => context.go('/student/leave'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
