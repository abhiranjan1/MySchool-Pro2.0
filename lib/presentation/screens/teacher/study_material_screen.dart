import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/study_material_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/study_material_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Lets a teacher share notes, worksheets, recordings and links with their
/// class, and lists what has already been shared.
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

  Future<void> _openAddDialog(BuildContext context, WidgetRef ref) async {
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
    await ref.read(studyMaterialListProvider.notifier).addMaterial(
      StudyMaterialEntity(
        id: 'material_${DateTime.now().microsecondsSinceEpoch}',
        schoolId: MockData.schoolId,
        classId: MockData.class10Id,
        sectionId: MockData.sectionAId,
        subjectId: subject,
        title: title,
        description: descriptionController.text.trim().nullIfEmpty,
        resourceUrl: urlController.text.trim().nullIfEmpty,
        type: type,
        uploadedBy: currentUser?.id ?? 'teacher',
        uploadedAt: DateTime.now(),
      ),
    );
    if (context.mounted) {
      context.showSuccessSnackBar('"$title" shared with the class');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final materialsAsync = ref.watch(studyMaterialListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddDialog(context, ref),
        icon: const Icon(Icons.upload_file),
        label: const Text('Share'),
      ),
      body: materialsAsync.when(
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
      ),
    );
  }
}
