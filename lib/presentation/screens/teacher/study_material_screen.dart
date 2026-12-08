import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/class_section_ids.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/study_material_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:edu_connect/presentation/providers/study_material_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Lets a teacher share notes, worksheets, recordings and links with their
/// class, and lists what has already been shared. Previously this always
/// read/wrote a single hardcoded "Class 10 / Section A" — now the teacher
/// picks which of the school's own classes/sections.
class StudyMaterialScreen extends ConsumerWidget {
  const StudyMaterialScreen({super.key});

  IconData _iconFor(StudyMaterialType type) {
    switch (type) {
      case StudyMaterialType.document:
        return Icons.description_outlined;
      case StudyMaterialType.video:
        return Icons.play_circle_outline;
      case StudyMaterialType.link:
        return Icons.link;
      case StudyMaterialType.other:
        return Icons.folder_outlined;
    }
  }

  Future<void> _openAddDialog(
    BuildContext context,
    WidgetRef ref,
    List<String> classes,
    List<String> sections,
  ) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final urlController = TextEditingController();
    final subjects = const [
      'subject_math',
      'subject_science',
      'subject_english',
      'subject_hindi',
    ];
    String subject = subjects.first;
    StudyMaterialType type = StudyMaterialType.document;
    String selectedClass = classes.firstWhere(
      (c) => classIdFor(c) == ref.read(studyMaterialClassIdProvider),
      orElse: () => classes.first,
    );
    String selectedSection = sections.firstWhere(
      (s) => sectionIdFor(s) == ref.read(studyMaterialSectionIdProvider),
      orElse: () => sections.first,
    );

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setState) {
            return AlertDialog(
              title: const Text('Share Study Material'),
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
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: urlController,
                      decoration: const InputDecoration(
                        labelText: 'Resource link',
                        hintText: 'Drive / YouTube / external link',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: subject,
                      decoration: const InputDecoration(labelText: 'Subject'),
                      items: subjects
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.replaceFirst('subject_', '').capitalize()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => subject = v ?? subject),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<StudyMaterialType>(
                      initialValue: type,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: StudyMaterialType.values
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(t.name.capitalize()),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => type = v ?? type),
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
                  child: const Text('Share'),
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
    final classId = classIdFor(selectedClass);
    final sectionId = sectionIdFor(selectedSection);
    await ref.read(studyMaterialListProvider.notifier).addMaterial(
      StudyMaterialEntity(
        id: 'material_${DateTime.now().microsecondsSinceEpoch}',
        schoolId: ref.read(currentSchoolIdProvider),
        classId: classId,
        sectionId: sectionId,
        subjectId: subject,
        title: title,
        description: descriptionController.text.trim().nullIfEmpty,
        resourceUrl: urlController.text.trim().nullIfEmpty,
        type: type,
        uploadedBy: currentUser?.id ?? 'teacher',
        uploadedAt: DateTime.now(),
      ),
    );
    await ref
        .read(studyMaterialListProvider.notifier)
        .setClassAndSection(classId, sectionId);
    if (context.mounted) {
      context.showSuccessSnackBar('"$title" shared with the class');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        return _buildBody(context, ref, classes, sections);
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<String> classes,
    List<String> sections,
  ) {
    final materialsAsync = ref.watch(studyMaterialListProvider);
    final selectedClassId = ref.watch(studyMaterialClassIdProvider);
    final selectedSectionId = ref.watch(studyMaterialSectionIdProvider);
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
        onPressed: () => _openAddDialog(context, ref, classes, sections),
        icon: const Icon(Icons.upload_file),
        label: const Text('Share'),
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
                          .read(studyMaterialListProvider.notifier)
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
                          .read(studyMaterialListProvider.notifier)
                          .setClassAndSection(classIdFor(selectedClass), sectionIdFor(s));
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildList(context, ref, materialsAsync)),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<StudyMaterialEntity>> materialsAsync,
  ) {
    return materialsAsync.when(
        loading: () =>
            const ShimmerList(padding: EdgeInsets.fromLTRB(16, 16, 16, 88)),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load study materials',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () =>
              ref.read(studyMaterialListProvider.notifier).refresh(),
        ),
        data: (materials) {
          if (materials.isEmpty) {
            return const EmptyState(
              icon: Icons.folder_outlined,
              title: 'No study materials yet',
              message: 'Tap "Share" to upload notes, worksheets, or recordings.',
            );
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(studyMaterialListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: materials.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final material = materials[index];
                return GlassCard(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(
                        _iconFor(material.type),
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(material.title),
                    subtitle: Text(
                      '${material.subjectId.replaceFirst('subject_', '').capitalize()} · '
                      '${DateFormat('MMM d, yyyy').format(material.uploadedAt)}'
                      '${material.description != null ? '\n${material.description}' : ''}',
                    ),
                    isThreeLine: material.description != null,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'delete') {
                          await ref
                              .read(studyMaterialListProvider.notifier)
                              .deleteMaterial(material.id);
                          if (context.mounted) {
                            context.showSuccessSnackBar(
                              '"${material.title}" removed',
                            );
                          }
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'delete', child: Text('Remove')),
                      ],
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
