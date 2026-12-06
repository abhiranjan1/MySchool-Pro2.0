import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/exam_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Average percentage across every published result of [examId], or null
/// if there are no results yet. Local to this screen — reports are a
/// read-only aggregation, not a shared app state.
final _examAverageProvider = FutureProvider.family<double?, String>((ref, examId) async {
  final repo = ref.read(examResultRepositoryProvider);
  final results = await repo.getResultsByExam(examId);
  if (results.isEmpty) return null;
  final totalPercent = results.fold<double>(0, (sum, r) => sum + r.percentage);
  return totalPercent / results.length;
});

class TeacherReportsScreen extends ConsumerWidget {
  const TeacherReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentListProvider);
    final attendanceAsync = ref.watch(attendanceProvider);
    final homeworkAsync = ref.watch(homeworkListProvider);
    final examsAsync = ref.watch(examListProvider);

    final classSize = studentsAsync.maybeWhen(
      data: (s) => s.length,
      orElse: () => null,
    );
    final attendancePercent = attendanceAsync.maybeWhen(
      data: (s) => s.stats.attendancePercentage.round(),
      orElse: () => null,
    );
    final homeworkCount = homeworkAsync.maybeWhen(
      data: (items) => items.length,
      orElse: () => null,
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Class Size',
                value: classSize == null ? '—' : '$classSize',
                icon: Icons.groups,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: "Today's Attendance",
                value: attendancePercent == null ? '—' : '$attendancePercent%',
                icon: Icons.fact_check,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Exam Performance', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        examsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Could not load exams: $error'),
          data: (exams) {
            if (exams.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No exams scheduled yet.'),
              );
            }
            return GlassCard(
              child: Column(
                children: exams
                    .map((exam) => _ExamAverageRow(examId: exam.id, examName: exam.name))
                    .toList(),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text('Reports', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _reportTile(
          context,
          'Attendance Summary',
          attendancePercent == null
              ? 'Loading…'
              : 'Today\'s class attendance: $attendancePercent%',
          Icons.fact_check,
          onTap: () => context.push('/teacher/attendance'),
        ),
        _reportTile(
          context,
          'Homework Compliance',
          homeworkCount == null
              ? 'Loading…'
              : '$homeworkCount homework item(s) issued to this class',
          Icons.assignment_turned_in,
          onTap: () => context.push('/teacher/homework'),
        ),
        _reportTile(
          context,
          'Student Progress',
          classSize == null ? 'Loading…' : '$classSize students on roster',
          Icons.trending_up,
          onTap: () => context.push('/teacher/marks'),
        ),
      ],
    );
  }

  Widget _reportTile(
    BuildContext context,
    String title,
    String sub,
    IconData icon, {
    required VoidCallback onTap,
  }) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: onTap,
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _ExamAverageRow extends ConsumerWidget {
  const _ExamAverageRow({required this.examId, required this.examName});

  final String examId;
  final String examName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final averageAsync = ref.watch(_examAverageProvider(examId));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(examName, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          averageAsync.when(
            loading: () => const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            error: (_, __) => const Text('—'),
            data: (average) => Text(
              average == null ? 'No results yet' : '${average.round()}% avg',
            ),
          ),
        ],
      ),
    );
  }
}
