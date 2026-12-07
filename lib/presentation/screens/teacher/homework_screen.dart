import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TeacherHomeworkScreen extends ConsumerWidget {
  const TeacherHomeworkScreen({super.key});

  Future<void> _openAssignDialog(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final subjects = const ['Mathematics', 'Science', 'English', 'Social Studies'];
    String subject = subjects.first;
    DateTime dueDate = DateTime.now().add(const Duration(days: 3));

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('Assign Homework'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: subject,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      items: subjects
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) => setState(() => subject = v ?? subject),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Due: ${dueDate.day}/${dueDate.month}/${dueDate.year}',
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: dueDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 180)),
                            );
                            if (picked != null) setState(() => dueDate = picked);
                          },
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: const Text('Pick date'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Assign'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created != true || !context.mounted) return;
    final title = titleController.text.trim();
    if (title.isEmpty) {
      context.showErrorSnackBar('Title is required');
      return;
    }

    final currentUser = ref.read(currentUserProvider);
    await ref.read(homeworkRepositoryProvider).createHomework(
          HomeworkEntity(
            id: 'hw_${DateTime.now().microsecondsSinceEpoch}',
            schoolId: MockData.schoolId,
            classId: MockData.class10Id,
            sectionId: MockData.sectionAId,
            subjectId: subject,
            title: title,
            description: descriptionController.text.trim().nullIfEmpty,
            assignedBy: currentUser?.id ?? 'teacher',
            assignedAt: DateTime.now(),
            dueDate: dueDate,
            status: HomeworkStatus.active,
          ),
        );
    await ref.read(homeworkListProvider.notifier).refresh();
    if (context.mounted) {
      context.showSuccessSnackBar('"$title" assigned to class');
    }
  }

  Color _statusColor(HomeworkStatus status) {
    switch (status) {
      case HomeworkStatus.active:
        return AppColors.info;
      case HomeworkStatus.completed:
        return AppColors.success;
      case HomeworkStatus.cancelled:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeworkAsync = ref.watch(homeworkListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAssignDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Assign'),
      ),
      body: homeworkAsync.when(
        loading: () => const ShimmerList(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 88),
        ),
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
              title: 'No homework assigned yet',
              message: 'Tap "Assign" to set homework for your class.',
            );
          }
          final sorted = List.of(items)
            ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
          return RefreshIndicator(
            onRefresh: () => ref.read(homeworkListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: sorted.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = sorted[index];
                final color = _statusColor(item.status);
                return GlassCard(
                  child: ListTile(
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${item.subjectId.prettifySubject} · Due ${item.dueDate.day}/${item.dueDate.month}/${item.dueDate.year}'
                      '${item.isOverdue ? ' · Overdue' : ''}',
                    ),
                    trailing: Chip(
                      label: Text(
                        item.status.name,
                        style: TextStyle(color: color, fontSize: 12),
                      ),
                      backgroundColor: color.withValues(alpha: 0.12),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
