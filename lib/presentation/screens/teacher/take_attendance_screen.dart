import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:edu_connect/presentation/screens/teacher/attendance_qr_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TakeAttendanceScreen extends ConsumerStatefulWidget {
  const TakeAttendanceScreen({super.key});

  @override
  ConsumerState<TakeAttendanceScreen> createState() =>
      _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends ConsumerState<TakeAttendanceScreen> {
  // Local overrides keyed by studentId, seeded from the loaded day's
  // records and mutated as the teacher toggles each row.
  final Map<String, AttendanceStatus> _overrides = {};
  bool _saving = false;

  Future<void> _pickDate() async {
    final current = ref.read(attendanceDateProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _overrides.clear();
      await ref.read(attendanceProvider.notifier).setDate(picked);
    }
  }

  Future<void> _submit(List<StudentEntity> students) async {
    setState(() => _saving = true);
    final date = ref.read(attendanceDateProvider);
    final normalized = DateTime(date.year, date.month, date.day);
    final currentUser = ref.read(currentUserProvider);
    final records = students.map((student) {
      final status = _overrides[student.id] ?? AttendanceStatus.present;
      return AttendanceEntity(
        id: 'att_${student.id}_${normalized.toIso8601String()}',
        studentId: student.id,
        classId: MockData.class10Id,
        sectionId: MockData.sectionAId,
        schoolId: MockData.schoolId,
        date: normalized,
        status: status,
        markedBy: currentUser?.id,
        markedAt: DateTime.now(),
      );
    }).toList();

    await ref.read(attendanceProvider.notifier).markAttendance(
          records: records,
          markedBy: currentUser?.id ?? 'teacher',
        );

    if (!mounted) return;
    setState(() => _saving = false);
    context.showSuccessSnackBar('Attendance saved for ${students.length} students');
  }

  @override
  Widget build(BuildContext context) {
    final attendanceAsync = ref.watch(attendanceProvider);
    final studentsAsync = ref.watch(studentListProvider);
    final date = ref.watch(attendanceDateProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => showAttendanceQrDialog(
                  context: context,
                  schoolId: MockData.schoolId,
                  classId: MockData.class10Id,
                  sectionId: MockData.sectionAId,
                  createdBy: ref.read(currentUserProvider)?.id ?? 'teacher',
                ),
                icon: const Icon(Icons.qr_code_2),
                tooltip: 'Generate scan-in QR',
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                tooltip: 'Select date',
              ),
            ],
          ),
        ),
        Expanded(
          child: studentsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load roster',
              message: '$error',
              isError: true,
            ),
            data: (students) {
              if (students.isEmpty) {
                return const EmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No students in this class',
                );
              }

              return attendanceAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => EmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load attendance',
                  message: '$error',
                  isError: true,
                  actionLabel: 'Retry',
                  onAction: () => ref.read(attendanceProvider.notifier).refresh(),
                ),
                data: (dayState) {
                  final byStudent = {
                    for (final r in dayState.records) r.studentId: r.status,
                  };
                  final statuses = {
                    for (final s in students)
                      s.id: _overrides[s.id] ??
                          byStudent[s.id] ??
                          AttendanceStatus.present,
                  };
                  final presentCount = statuses.values
                      .where((s) => s == AttendanceStatus.present)
                      .length;
                  final absentCount = statuses.values
                      .where((s) => s == AttendanceStatus.absent)
                      .length;

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: StatCard(
                                label: 'Present',
                                value: '$presentCount',
                                icon: Icons.check_circle,
                                trend: '${((presentCount / students.length) * 100).round()}%',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatCard(
                                label: 'Absent',
                                value: '$absentCount',
                                icon: Icons.cancel,
                                trend: absentCount == 0 ? 'All in!' : 'Review',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => setState(() {
                                for (final s in students) {
                                  _overrides[s.id] = AttendanceStatus.present;
                                }
                              }),
                              icon: const Icon(Icons.done_all, size: 18),
                              label: const Text('All Present'),
                            ),
                            TextButton.icon(
                              onPressed: () => setState(() {
                                for (final s in students) {
                                  _overrides[s.id] = AttendanceStatus.absent;
                                }
                              }),
                              icon: const Icon(Icons.clear_all, size: 18),
                              label: const Text('All Absent'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: students.length,
                          itemBuilder: (context, index) {
                            final student = students[index];
                            final status = statuses[student.id]!;
                            final isPresent = status == AttendanceStatus.present;
                            return GlassCard(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: isPresent
                                        ? AppColors.success.withValues(alpha: 0.15)
                                        : AppColors.error.withValues(alpha: 0.15),
                                    child: Text(
                                      student.fullName.isNotEmpty
                                          ? student.fullName[0]
                                          : '?',
                                      style: TextStyle(
                                        color: isPresent
                                            ? AppColors.success
                                            : AppColors.error,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          student.fullName,
                                          style: const TextStyle(fontWeight: FontWeight.w600),
                                        ),
                                        Text(
                                          'Roll ${student.rollNumber ?? '—'}',
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SegmentedButton<AttendanceStatus>(
                                    segments: const [
                                      ButtonSegment(
                                        value: AttendanceStatus.present,
                                        label: Text('P'),
                                        icon: Icon(Icons.check, size: 16),
                                      ),
                                      ButtonSegment(
                                        value: AttendanceStatus.absent,
                                        label: Text('A'),
                                        icon: Icon(Icons.close, size: 16),
                                      ),
                                      ButtonSegment(
                                        value: AttendanceStatus.late,
                                        label: Text('L'),
                                        icon: Icon(Icons.schedule, size: 16),
                                      ),
                                    ],
                                    selected: {status},
                                    onSelectionChanged: (s) => setState(
                                      () => _overrides[student.id] = s.first,
                                    ),
                                    style: const ButtonStyle(
                                      visualDensity: VisualDensity.compact,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: FilledButton.icon(
                            onPressed: _saving ? null : () => _submit(students),
                            icon: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.send),
                            label: const Text('Submit Attendance'),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
