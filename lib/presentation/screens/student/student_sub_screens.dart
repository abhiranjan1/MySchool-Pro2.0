import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:edu_connect/presentation/screens/shared/academic_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'This Month',
          value: '22/23 days',
          icon: Icons.calendar_month,
          trend: '96% present',
        ),
        const SizedBox(height: 16),
        ...['Mon', 'Tue', 'Wed', 'Thu', 'Fri'].map(
          (d) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(d),
              trailing: Icon(Icons.check_circle, color: AppColors.success),
            ),
          ),
        ),
      ],
    );
  }
}

class StudentHomeworkScreen extends StatelessWidget {
  const StudentHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: ListTile(
            title: const Text('Algebra Worksheet Ch.5'),
            subtitle: const Text('Due tomorrow · Mathematics'),
            trailing: Chip(label: const Text('Pending')),
          ),
        ),
        GlassCard(
          margin: const EdgeInsets.only(top: 8),
          child: ListTile(
            title: const Text('Science Lab Report'),
            subtitle: const Text('Due Friday · Science'),
            trailing: Chip(label: const Text('Pending')),
          ),
        ),
      ],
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

class StudentNoticesScreen extends StatelessWidget {
  const StudentNoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: ListTile(
            title: const Text('Sports Day Registration'),
            subtitle: const Text('Register by Friday'),
          ),
        ),
      ],
    );
  }
}
