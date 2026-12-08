import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/domain/entities/leave_request_entity.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/leave_provider.dart';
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

/// Real, Firestore-backed leave request screen for students - mirrors
/// TeacherLeaveRequestScreen but for the student role. Replaces the old
/// StudentLeaveRequestScreen in student_extra_screens.dart, which only
/// showed a snackbar and never persisted anything (that file is dead
/// code: no route ever pointed to it).
class StudentLeaveRequestScreen extends ConsumerStatefulWidget {
  const StudentLeaveRequestScreen({super.key});

  @override
  ConsumerState<StudentLeaveRequestScreen> createState() =>
      _StudentLeaveRequestScreenState();
}

class _StudentLeaveRequestScreenState
    extends ConsumerState<StudentLeaveRequestScreen> {
  String _leaveType = 'medical';
  DateTime? _from;
  DateTime? _to;
  final _reason = TextEditingController();
  bool _submitting = false;

  static const _leaveTypes = {
    'medical': 'Medical Leave',
    'personal': 'Personal Leave',
    'family': 'Family Emergency',
  };

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => isFrom ? _from = picked : _to = picked);
    }
  }

  Future<void> _submit() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;
    if (_from == null || _to == null) {
      context.showErrorSnackBar('Pick a start and end date');
      return;
    }
    if (_reason.text.trim().isEmpty) {
      context.showErrorSnackBar('Reason is required');
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(leaveRequestsProvider.notifier).submit(
            requesterId: currentUser.id,
            requesterName: currentUser.displayName,
            requesterRole: 'student',
            leaveType: _leaveType,
            startDate: _from!,
            endDate: _to!,
            reason: _reason.text.trim(),
          );
      if (!mounted) return;
      setState(() {
        _from = null;
        _to = null;
        _reason.clear();
      });
      context.showSuccessSnackBar('Leave request sent to your class teacher');
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Could not submit request: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Color _statusColor(LeaveRequestStatus status) {
    switch (status) {
      case LeaveRequestStatus.approved:
        return AppColors.success;
      case LeaveRequestStatus.rejected:
        return AppColors.error;
      case LeaveRequestStatus.pending:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final myRequestsAsync = currentUser == null
        ? const AsyncValue<List<LeaveRequestEntity>>.data(<LeaveRequestEntity>[])
        : ref.watch(myLeaveRequestsProvider(currentUser.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apply for Leave',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _leaveType,
                decoration: const InputDecoration(labelText: 'Leave Type'),
                items: _leaveTypes.entries
                    .map(
                      (e) => DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _leaveType = v ?? _leaveType),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _from == null
                            ? 'From'
                            : '${_from!.day}/${_from!.month}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _to == null ? 'To' : '${_to!.day}/${_to!.month}',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Reason',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(_submitting ? 'Submitting...' : 'Submit'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Recent Requests', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        myRequestsAsync.when(
          loading: () => const ShimmerList(padding: EdgeInsets.only(top: 4)),
          error: (error, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Could not load requests: $error'),
          ),
          data: (myRequests) {
            if (myRequests.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No leave requests yet.'),
              );
            }
            return Column(
              children: myRequests
                  .map(
                    (r) => GlassCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(_leaveTypes[r.leaveType] ?? r.leaveType),
                        subtitle: Text(
                          '${r.startDate.day}/${r.startDate.month} – ${r.endDate.day}/${r.endDate.month}',
                        ),
                        trailing: Chip(
                          label: Text(
                            r.status.name.capitalize(),
                            style: TextStyle(
                              color: _statusColor(r.status),
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor:
                              _statusColor(r.status).withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
