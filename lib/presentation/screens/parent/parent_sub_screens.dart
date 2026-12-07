import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:edu_connect/presentation/screens/shared/academic_widgets.dart';
import 'package:edu_connect/presentation/screens/shared/bus_tracking_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ParentAttendanceScreen extends StatelessWidget {
  const ParentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MyStudentGate(
      builder: (context, studentId) => _AttendanceBody(studentId: studentId),
    );
  }
}

class _AttendanceBody extends ConsumerWidget {
  const _AttendanceBody({required this.studentId});

  final String studentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentAsync = ref.watch(myStudentProvider);
    final attendanceAsync = ref.watch(studentAttendanceProvider(studentId));

    return attendanceAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load attendance',
        message: '$error',
        isError: true,
      ),
      data: (records) {
        final name = studentAsync.valueOrNull?.fullName ?? 'Your child';

        if (records.isEmpty) {
          return EmptyState(
            icon: Icons.fact_check_outlined,
            title: 'No attendance records yet',
            message: '$name has no attendance marked in the last 30 days.',
          );
        }

        final present = records
            .where(
              (r) =>
                  r.status == AttendanceStatus.present ||
                  r.status == AttendanceStatus.late ||
                  r.status == AttendanceStatus.halfDay,
            )
            .length;
        final percentage = (present / records.length * 100).round();
        final hadAbsence = records.any(
          (r) =>
              r.status == AttendanceStatus.absent ||
              r.status == AttendanceStatus.excused,
        );
        final lastAbsence = hadAbsence
            ? records.firstWhere(
                (r) =>
                    r.status == AttendanceStatus.absent ||
                    r.status == AttendanceStatus.excused,
              )
            : null;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            StatCard(
              label: name,
              value: '$percentage% this month',
              icon: Icons.fact_check,
            ),
            const SizedBox(height: 16),
            if (lastAbsence != null)
              GlassCard(
                child: ListTile(
                  title: const Text('Last absence'),
                  subtitle: Text(
                    '${DateFormat('d MMM yyyy').format(lastAbsence.date)} — '
                    '${_statusLabel(lastAbsence.status)}'
                    '${lastAbsence.remarks != null ? ' (${lastAbsence.remarks})' : ''}',
                  ),
                ),
              )
            else
              const GlassCard(
                child: ListTile(
                  title: Text('No absences'),
                  subtitle: Text(
                    'Present every recorded day in the last 30 days.',
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text('Recent days', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...records.take(10).map(
                  (r) => GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(DateFormat('EEE, d MMM').format(r.date)),
                      trailing: _StatusChip(status: r.status),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }

  String _statusLabel(AttendanceStatus status) {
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
        return 'Excused leave';
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    final isGood = status == AttendanceStatus.present ||
        status == AttendanceStatus.late ||
        status == AttendanceStatus.halfDay;
    final color = isGood ? AppColors.success : AppColors.error;
    final label = switch (status) {
      AttendanceStatus.present => 'Present',
      AttendanceStatus.absent => 'Absent',
      AttendanceStatus.late => 'Late',
      AttendanceStatus.halfDay => 'Half day',
      AttendanceStatus.excused => 'Excused',
    };

    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }
}

class ParentFeesScreen extends StatelessWidget {
  const ParentFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MyStudentGate(
      builder: (context, studentId) => FeeStatementView(studentId: studentId),
    );
  }
}

class ParentHomeworkScreen extends ConsumerWidget {
  const ParentHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeworkAsync = ref.watch(homeworkListProvider);
    final studentAsync = ref.watch(myStudentProvider);
    final childName = studentAsync.valueOrNull?.fullName ?? 'your child';

    return homeworkAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load homework',
        message: '$error',
        isError: true,
      ),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_outlined,
            title: 'No homework assigned',
            message: 'Nothing pending right now.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(homeworkListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final hw = items[index];
              final overdue = hw.isOverdue;
              return GlassCard(
                child: ListTile(
                  title: Text(hw.title),
                  subtitle: Text(
                    '${hw.subjectId.prettifySubject} · $childName · '
                    'Due ${DateFormat('d MMM').format(hw.dueDate)}',
                  ),
                  trailing: Icon(
                    overdue ? Icons.warning_amber_rounded : Icons.assignment,
                    color: overdue ? AppColors.error : AppColors.warning,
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

class ParentResultsScreen extends StatelessWidget {
  const ParentResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MyStudentGate(
      builder: (context, studentId) => ReportCardView(studentId: studentId),
    );
  }
}

class ParentBusScreen extends StatelessWidget {
  const ParentBusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BusTrackingView();
  }
}
