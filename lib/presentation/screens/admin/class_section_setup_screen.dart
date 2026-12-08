import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/domain/entities/school_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lets a school's own Admin/Principal manage their classes and sections —
/// the master data every admission form, timetable, and attendance screen
/// depends on.
///
/// Before this screen existed, classes ('Nursery', '1', '6', '9', '11') and
/// sections ('A', 'B', 'C') were hardcoded directly into the Admission
/// form - a fixed, incomplete list no school could change, and the
/// `classes`/`sections` Firestore collections reserved for this were never
/// used anywhere.
class ClassSectionSetupScreen extends ConsumerStatefulWidget {
  const ClassSectionSetupScreen({super.key});

  @override
  ConsumerState<ClassSectionSetupScreen> createState() =>
      _ClassSectionSetupScreenState();
}

class _ClassSectionSetupScreenState
    extends ConsumerState<ClassSectionSetupScreen> {
  bool _saving = false;

  Future<void> _addClass(SchoolEntity school) async {
    final name = await _promptForName(context, title: 'Add class');
    if (name == null || name.trim().isEmpty) return;
    final updated = [...school.classes, name.trim()];
    await _save(school.copyWith(classes: updated));
  }

  Future<void> _removeClass(SchoolEntity school, String name) async {
    final updated = school.classes.where((c) => c != name).toList();
    await _save(school.copyWith(classes: updated));
  }

  Future<void> _addSection(SchoolEntity school) async {
    final name = await _promptForName(context, title: 'Add section');
    if (name == null || name.trim().isEmpty) return;
    final updated = [...school.sections, name.trim()];
    await _save(school.copyWith(sections: updated));
  }

  Future<void> _removeSection(SchoolEntity school, String name) async {
    final updated = school.sections.where((s) => s != name).toList();
    await _save(school.copyWith(sections: updated));
  }

  Future<String?> _promptForName(
    BuildContext context, {
    required String title,
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. 7 or D'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _save(SchoolEntity updated) async {
    setState(() => _saving = true);
    try {
      await ref.read(schoolRepositoryProvider).updateSchool(updated);
      ref.invalidate(currentSchoolProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _chipSection({
    required String title,
    required List<String> values,
    required VoidCallback onAdd,
    required void Function(String) onRemove,
  }) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: _saving ? null : onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (values.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('None yet — tap Add to create one.'),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: values
                  .map(
                    (v) => Chip(
                      label: Text(v),
                      onDeleted: _saving ? null : () => onRemove(v),
                      deleteIcon: const Icon(Icons.close, size: 16),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final schoolAsync = ref.watch(currentSchoolProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Classes & Sections')),
      body: schoolAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load school settings',
          message: '$error',
          isError: true,
        ),
        data: (school) {
          if (school == null) {
            return const EmptyState(
              icon: Icons.apartment_outlined,
              title: 'No school linked to this account',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'These are the classes and sections your admission form, '
                'timetable, and attendance screens use. Add or remove them '
                'to match your school.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              _chipSection(
                title: 'Classes',
                values: school.classes,
                onAdd: () => _addClass(school),
                onRemove: (name) => _removeClass(school, name),
              ),
              const SizedBox(height: 16),
              _chipSection(
                title: 'Sections',
                values: school.sections,
                onAdd: () => _addSection(school),
                onRemove: (name) => _removeSection(school, name),
              ),
            ],
          );
        },
      ),
    );
  }
}
