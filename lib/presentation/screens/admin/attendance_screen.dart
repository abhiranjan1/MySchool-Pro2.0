import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class AdminAttendanceScreen extends ConsumerWidget {
  const AdminAttendanceScreen({super.key});

  Color _statusColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return AppColors.success;
      case AttendanceStatus.absent:
        return AppColors.error;
      case AttendanceStatus.late:
      case AttendanceStatus.halfDay:
        return AppColors.warning;
      case AttendanceStatus.excused:
        return AppColors.secondary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dayAsync = ref.watch(attendanceProvider);
    final selectedDate = ref.watch(attendanceDateProvider);
    final studentsAsync = ref.watch(studentListProvider);
    final namesById = {
      for (final student in studentsAsync.valueOrNull ?? [])
        student.id: student.fullName,
    };

    return dayAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load attendance',
        message: error.toString(),
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(attendanceProvider.notifier).refresh(),
      ),
      data: (dayState) {
        final stats = dayState.stats;
        return RefreshIndicator(
          onRefresh: () => ref.read(attendanceProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        DateFormat('dd MMM yyyy').format(selectedDate),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: TextButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: const Text('Change'),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 365),
                            ),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            await ref
                                .read(attendanceProvider.notifier)
                                .setDate(picked);
                          }
                        },
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _summary(
                          'Present',
                          '${stats.present}',
                          AppColors.success,
                        ),
                        _summary('Absent', '${stats.absent}', AppColors.error),
                        _summary(
                          'Rate',
                          '${stats.attendancePercentage.toStringAsFixed(1)}%',
                          AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (dayState.records.isEmpty)
                const EmptyState(
                  icon: Icons.event_busy,
                  title: 'No attendance marked',
                  message:
                      'Attendance for this date has not been recorded yet.',
                )
              else
                ...dayState.records.map((record) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _statusColor(record.status),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              namesById[record.studentId] ??
                                  'Student ${record.studentId}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(record.status.name.capitalize()),
                        ],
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

  Widget _summary(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label),
      ],
    );
  }
}
