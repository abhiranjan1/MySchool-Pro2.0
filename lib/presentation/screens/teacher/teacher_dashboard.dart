import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/domain/entities/teacher_entity.dart';
import 'package:edu_connect/domain/entities/timetable_entry_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/teacher_provider.dart';
import 'package:edu_connect/presentation/providers/timetable_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class TeacherDashboard extends ConsumerWidget {
  const TeacherDashboard({super.key});

  TeacherEntity? _findMe(WidgetRef ref, String? userId) {
    if (userId == null) return null;
    final teachersAsync = ref.watch(teacherListProvider);
    return teachersAsync.maybeWhen(
      data: (teachers) {
        for (final t in teachers) {
          if (t.userId == userId) return t;
        }
        return null;
      },
      orElse: () => null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final me = _findMe(ref, currentUser?.id);

    final attendanceAsync = ref.watch(attendanceProvider);
    final homeworkAsync = ref.watch(homeworkListProvider);
    final timetableAsync = ref.watch(timetableEntriesProvider);

    final attendancePercent = attendanceAsync.maybeWhen(
      data: (s) => s.stats.attendancePercentage.round(),
      orElse: () => null,
    );
    final activeHomeworkCount = homeworkAsync.maybeWhen(
      data: (items) =>
          items.where((h) => h.status == HomeworkStatus.active).length,
      orElse: () => null,
    );

    final todayIndex = DateTime.now().weekday - 1; // 0=Mon..6=Sun
    final todaysClasses = timetableAsync.maybeWhen<List<TimetableEntryEntity>>(
      data: (entries) {
        if (todayIndex < 0 || todayIndex > 4) return const [];
        final todays = entries.where((e) => e.day == todayIndex).toList()
          ..sort((a, b) => a.period.compareTo(b.period));
        if (me != null) {
          final mine = todays.where((e) => e.teacherId == me.id).toList();
          return mine.isEmpty ? todays : mine;
        }
        return todays;
      },
      orElse: () => const [],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (me != null) ...[
            GlassCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(
                      me.fullName.isNotEmpty ? me.fullName[0] : '?',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          me.fullName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          me.subjects.isEmpty
                              ? me.department ?? 'Teacher'
                              : me.subjects.join(', '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          StatCard(
            label: "Today's Classes",
            value: '${todaysClasses.length}',
            icon: FontAwesomeIcons.chalkboardUser.data,
            trend: todaysClasses.isEmpty
                ? 'No periods today'
                : 'Next: Period ${todaysClasses.first.period} · ${todaysClasses.first.subject}',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: "Today's Attendance",
                  value: attendancePercent == null ? '—' : '$attendancePercent%',
                  icon: FontAwesomeIcons.clipboardCheck.data,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Active Homework',
                  value: activeHomeworkCount == null
                      ? '—'
                      : '$activeHomeworkCount',
                  icon: FontAwesomeIcons.clipboardList.data,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _actionChip(context, 'Take Attendance', FontAwesomeIcons.clipboardCheck.data, '/teacher/attendance'),
              _actionChip(context, 'Assign Homework', FontAwesomeIcons.clipboardList.data, '/teacher/homework'),
              _actionChip(context, 'Enter Marks', FontAwesomeIcons.star.data, '/teacher/marks'),
              _actionChip(context, 'Leave Request', FontAwesomeIcons.umbrellaBeach.data, '/teacher/leave'),
              _actionChip(context, 'Study Materials', FontAwesomeIcons.folderOpen.data, '/teacher/materials'),
              _actionChip(context, 'Online Class', FontAwesomeIcons.video.data, '/teacher/online-class'),
              _actionChip(context, 'Reports', FontAwesomeIcons.chartColumn.data, '/teacher/reports'),
            ],
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's Schedule", style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                if (todaysClasses.isEmpty)
                  const Text('No periods scheduled today.')
                else
                  ...todaysClasses.map(
                    (e) => _scheduleRow('Period ${e.period}', e.subject),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionChip(BuildContext context, String label, IconData icon, String path) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label),
      onPressed: () => context.go(path),
    );
  }

  Widget _scheduleRow(String time, String subject) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 90, child: Text(time, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(subject)),
        ],
      ),
    );
  }
}
