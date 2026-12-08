import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/class_section_ids.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Teacher's homework list + "Assign" flow for a specific class/section.
/// Previously this always read/wrote a single hardcoded "Class 10 / Section
/// A" — now the teacher picks which of the school's own classes/sections
/// they're assigning to, and the list only ever shows that class's
/// homework.
class TeacherHomeworkScreen extends ConsumerStatefulWidget {
  const TeacherHomeworkScreen({super.key});

  @override
  ConsumerState<TeacherHomeworkScreen> createState() =>
      _TeacherHomeworkScreenState();
}

class _TeacherHomeworkScreenState extends ConsumerState<TeacherHomeworkScreen> {
  bool _initialized = false;

  void _initializeSelectionIfNeeded(String firstClass, String firstSection) {
    if (_initialized) return;
    if (ref.read(homeworkClassIdProvider).isEmpty) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(homeworkListProvider.notifier)
            .setClassAndSection(classIdFor(firstClass), sectionIdFor(firstSection));
      });
    } else {
      _initialized = true;
    }
  }

  Future<void> _openAssignDialog(
    BuildContext context,
    WidgetRef ref,
    List<String> classes,
    List<String> sections,
  ) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final subjects = const ['Mathematics', 'Science', 'English', 'Social Studies'];
    String subject = subjects.first;
    DateTime dueDate = DateTime.now().add(const Duration(days: 3));
    String selectedClass = classes.firstWhere(
      (c) => classIdFor(c) == ref.read(homeworkClassIdProvider),
      orElse: () => classes.first,
    );
    String selectedSection = sections.firstWhere(
      (s) => sectionIdFor(s) == ref.read(homeworkSectionIdProvider),
      orElse: () => sections.first,
    );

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
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedClass,
                            decoration: const InputDecoration(labelText: 'Class'),
                            items: classes
                                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => selectedClass = v ?? selectedClass),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedSection,
                            decoration: const InputDecoration(labelText: 'Section'),
                            items: sections
                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => selectedSection = v ?? selectedSection),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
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

    final classId = classIdFor(selectedClass);
    final sectionId = sectionIdFor(selectedSection);
    final currentUser = ref.read(currentUserProvider);
    await ref.read(homeworkRepositoryProvider).createHomework(
          HomeworkEntity(
            id: 'hw_${DateTime.now().microsecondsSinceEpoch}',
            schoolId: ref.read(currentSchoolIdProvider),
            classId: classId,
            sectionId: sectionId,
            subjectId: subject,
            title: title,
            description: descriptionController.text.trim().nullIfEmpty,
            assignedBy: currentUser?.id ?? 'teacher',
            assignedAt: DateTime.now(),
            dueDate: dueDate,
            status: HomeworkStatus.active,
          ),
        );
    // Switch the list to whichever class/section was just assigned to, so
    // the new homework is immediately visible.
    await ref.read(homeworkListProvider.notifier).setClassAndSection(classId, sectionId);
    if (context.mounted) {
      context.showSuccessSnackBar('"$title" assigned to $selectedClass-$selectedSection');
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
  Widget build(BuildContext context) {
    final schoolAsync = ref.watch(currentSchoolProvider);

    return schoolAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load school settings',
        message: '$err',
      ),
      data: (school) {
        final classes = school?.classes ?? const [];
        final sections = school?.sections ?? const [];
        if (classes.isEmpty || sections.isEmpty) {
          return const EmptyState(
            icon: Icons.class_outlined,
            title: 'No classes/sections set up yet',
            message: 'Ask your admin to set these up under "Classes & Sections".',
          );
        }
        _initializeSelectionIfNeeded(classes.first, sections.first);
        return _buildBody(context, classes, sections);
      },
    );
  }

  Widget _buildBody(BuildContext context, List<String> classes, List<String> sections) {
    final homeworkAsync = ref.watch(homeworkListProvider);
    final selectedClassId = ref.watch(homeworkClassIdProvider);
    final selectedSectionId = ref.watch(homeworkSectionIdProvider);
    final selectedClass = classes.firstWhere(
      (c) => classIdFor(c) == selectedClassId,
      orElse: () => classes.first,
    );
    final selectedSection = sections.firstWhere(
      (s) => sectionIdFor(s) == selectedSectionId,
      orElse: () => sections.first,
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAssignDialog(context, ref, classes, sections),
        icon: const Icon(Icons.add),
        label: const Text('Assign'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedClass,
                    decoration: const InputDecoration(labelText: 'Class'),
                    items: classes
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (c) {
                      if (c == null) return;
                      ref
                          .read(homeworkListProvider.notifier)
                          .setClassAndSection(classIdFor(c), sectionIdFor(selectedSection));
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedSection,
                    decoration: const InputDecoration(labelText: 'Section'),
                    items: sections
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (s) {
                      if (s == null) return;
                      ref
                          .read(homeworkListProvider.notifier)
                          .setClassAndSection(classIdFor(selectedClass), sectionIdFor(s));
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: homeworkAsync.when(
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
                    message: 'Tap "Assign" to set homework for this class.',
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
          ),
        ],
      ),
    );
  }
}
