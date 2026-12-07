import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:edu_connect/presentation/providers/notice_provider.dart';
import 'package:edu_connect/presentation/screens/shared/academic_widgets.dart';
import 'package:edu_connect/presentation/screens/student/attendance_qr_scan_screen.dart';
import 'package:edu_connect/presentation/screens/student/homework_helper_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final _dateFormat = DateFormat('d MMM');

Color _attendanceColor(AttendanceStatus status) {
  switch (status) {
    case AttendanceStatus.present:
      return AppColors.success;
    case AttendanceStatus.absent:
      return AppColors.error;
    case AttendanceStatus.late:
    case AttendanceStatus.halfDay:
      return AppColors.warning;
    case AttendanceStatus.excused:
      return AppColors.info;
  }
}

String _attendanceLabel(AttendanceStatus status) {
  switch (status) {
    case AttendanceStatus.present:
      return 'Present';
    case AttendanceStatus.absent:
      return 'Absent';
    case AttendanceStatus.late:
      return 'Late';
    case AttendanceStatus.halfDay:
      return 'Half day';
    case AttendanceStatus.excused:
      return 'Excused';
  }
}

class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MyStudentGate(
      builder: (context, studentId) => _AttendanceHistory(studentId: studentId),
    );
  }
}

class _AttendanceHistory extends ConsumerWidget {
  const _AttendanceHistory({required this.studentId});

  final String studentId;

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final scanned = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AttendanceQrScanScreen()),
    );
    if (scanned == true) {
      await ref.read(studentAttendanceProvider(studentId).notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(studentAttendanceProvider(studentId));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _scan(context, ref),
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan to mark present'),
      ),
      body: recordsAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load attendance',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () =>
            ref.read(studentAttendanceProvider(studentId).notifier).refresh(),
      ),
      data: (records) {
        if (records.isEmpty) {
          return const EmptyState(
            icon: Icons.fact_check_outlined,
            title: 'No attendance records yet',
            message: 'Nothing has been marked in the last 30 days.',
          );
        }

        final presentLike = records
            .where((r) =>
                r.status == AttendanceStatus.present ||
                r.status == AttendanceStatus.late ||
                r.status == AttendanceStatus.halfDay)
            .length;
        final percentage =
            records.isEmpty ? 0.0 : (presentLike / records.length) * 100;

        return RefreshIndicator(
          onRefresh: () =>
              ref.read(studentAttendanceProvider(studentId).notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              StatCard(
                label: 'Last 30 days',
                value: '${percentage.toStringAsFixed(0)}%',
                icon: Icons.calendar_month,
                trend: '$presentLike/${records.length} present',
              ),
              const SizedBox(height: 16),
              ...records.map(
                (record) => GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(_dateFormat.format(record.date)),
                    subtitle:
                        record.remarks != null ? Text(record.remarks!) : null,
                    trailing: Chip(
                      label: Text(
                        _attendanceLabel(record.status),
                        style: TextStyle(
                          fontSize: 12,
                          color: _attendanceColor(record.status),
                        ),
                      ),
                      backgroundColor:
                          _attendanceColor(record.status).withValues(alpha: 0.12),
                      visualDensity: VisualDensity.compact,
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

class StudentHomeworkScreen extends ConsumerWidget {
  const StudentHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeworkAsync = ref.watch(homeworkListProvider);

    return homeworkAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load homework',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(homeworkListProvider.notifier).refresh(),
      ),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_outlined,
            title: 'No homework assigned',
            message: 'You\'re all caught up for now.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(homeworkListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final hw = items[index];
              final overdue = hw.isOverdue;
              final completed = hw.status == HomeworkStatus.completed;

              return GlassCard(
                child: ListTile(
                  onTap: () => showHomeworkHelperSheet(context, homework: hw),
                  title: Text(hw.title),
                  subtitle: Text(
                    '${hw.subjectId.prettifySubject} · Due ${_dateFormat.format(hw.dueDate)}',
                  ),
                  trailing: Chip(
                    label: Text(
                      completed
                          ? 'Completed'
                          : overdue
                              ? 'Overdue'
                              : 'Pending',
                      style: const TextStyle(fontSize: 12),
                    ),
                    backgroundColor: (completed
                            ? AppColors.success
                            : overdue
                                ? AppColors.error
                                : AppColors.warning)
                        .withValues(alpha: 0.12),
                    visualDensity: VisualDensity.compact,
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

class StudentFeesScreen extends StatelessWidget {
  const StudentFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MyStudentGate(
      builder: (context, studentId) => FeeStatementView(studentId: studentId),
    );
  }
}

class StudentResultsScreen extends StatelessWidget {
  const StudentResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MyStudentGate(
      builder: (context, studentId) => ReportCardView(studentId: studentId),
    );
  }
}

class StudentTimetableScreen extends ConsumerWidget {
  const StudentTimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(myStudentProvider);

    return studentAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load timetable',
        message: '$error',
        isError: true,
      ),
      data: (student) {
        if (student == null) {
          return const EmptyState(
            icon: Icons.person_off_outlined,
            title: 'No linked student record',
          );
        }
        return WeeklyTimetableView(
          classId: student.classId,
          sectionId: student.sectionId,
        );
      },
    );
  }
}

class StudentNoticesScreen extends ConsumerWidget {
  const StudentNoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticeListProvider);

    return noticesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load notices',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(noticeListProvider.notifier).refresh(),
      ),
      data: (notices) {
        if (notices.isEmpty) {
          return const EmptyState(
            icon: Icons.campaign_outlined,
            title: 'No notices right now',
          );
        }

        final sorted = [...notices]..sort((a, b) {
            if (a.isPinned != b.isPinned) {
              return a.isPinned ? -1 : 1;
            }
            return b.publishedAt.compareTo(a.publishedAt);
          });

        return RefreshIndicator(
          onRefresh: () => ref.read(noticeListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final notice = sorted[index];
              return GlassCard(
                child: ListTile(
                  leading: notice.isPinned
                      ? const Icon(Icons.push_pin, color: AppColors.primary)
                      : null,
                  title: Text(notice.title),
                  subtitle: Text(
                    notice.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Chip(
                    label: Text(
                      notice.priority.name,
                      style: const TextStyle(fontSize: 11),
                    ),
                    visualDensity: VisualDensity.compact,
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
