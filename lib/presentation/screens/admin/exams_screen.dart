import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/core/utils/class_section_ids.dart';
import 'package:edu_connect/domain/entities/exam_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/exam_provider.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class ExamsScreen extends ConsumerWidget {
  const ExamsScreen({super.key});

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final school = ref.read(currentSchoolProvider).valueOrNull;
    final defaultClassId = (school?.classes.isNotEmpty ?? false)
        ? classIdFor(school!.classes.first)
        : '';
    final classController = TextEditingController(text: defaultClassId);
    DateTime startDate = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create Exam'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Exam Name'),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: startDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setDialogState(() => startDate = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date'),
                  child: Text(DateFormat('MMM d, yyyy').format(startDate)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: classController,
                decoration: const InputDecoration(labelText: 'Class ID'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                ref
                    .read(examListProvider.notifier)
                    .addExam(
                      ExamEntity(
                        id: '',
                        schoolId: ref.read(currentSchoolIdProvider),
                        name: nameController.text.trim(),
                        type: 'unit_test',
                        classId: classController.text.trim(),
                        startDate: startDate,
                        endDate: startDate,
                        totalMarks: 100,
                        passingMarks: 35,
                        status: ExamStatus.scheduled,
                      ),
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(examListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Create Exam'),
      ),
      body: examsAsync.when(
        loading: () => const ShimmerList(itemCount: 4),
        error: (err, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load exams',
          message: '$err',
        ),
        data: (exams) {
          if (exams.isEmpty) {
            return const EmptyState(
              icon: Icons.quiz,
              title: 'No exams scheduled',
              message: 'Tap "Create Exam" to schedule your first exam.',
            );
          }
          final upcoming = exams.where((e) => e.isUpcoming).length;
          final classCount = exams.map((e) => e.classId).toSet().length;

          return RefreshIndicator(
            onRefresh: () => ref.read(examListProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Upcoming',
                        value: '$upcoming',
                        icon: Icons.event,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Classes',
                        value: '$classCount',
                        icon: Icons.class_,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Exam Schedule',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...exams.map((e) {
                  final isDone = e.status == ExamStatus.completed;
                  final isPlanning =
                      e.status == ExamStatus.scheduled &&
                      e.startDate.difference(DateTime.now()).inDays > 14;
                  final color = isDone
                      ? AppColors.success
                      : isPlanning
                      ? AppColors.warning
                      : AppColors.primary;
                  final dateLabel =
                      e.startDate == e.endDate ||
                          DateFormat('yMd').format(e.startDate) ==
                              DateFormat('yMd').format(e.endDate)
                      ? DateFormat('MMM d, yyyy').format(e.startDate)
                      : '${DateFormat('MMM d').format(e.startDate)}–${DateFormat('d, yyyy').format(e.endDate)}';
                  return GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.quiz, color: color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '$dateLabel · ${e.classId}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Chip(
                          label: Text(
                            e.status.name,
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: color.withValues(alpha: 0.12),
                          labelStyle: TextStyle(color: color),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
