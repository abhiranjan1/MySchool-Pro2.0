import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/utils/class_section_ids.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:edu_connect/presentation/providers/timetable_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Admin timetable editor/viewer. Previously this only ever offered a
/// single hardcoded "10-A" option — the one class that happened to exist in
/// the old demo data — so a real school with its own classes and sections
/// (see ClassSectionSetupScreen) could never view or edit any other
/// class's timetable. Now the class/section pickers come from the school's
/// own master data.
class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  bool _initialized = false;

  void _initializeSelectionIfNeeded(String firstClass, String firstSection) {
    if (_initialized) return;
    final currentClass = ref.read(timetableClassIdProvider);
    if (currentClass.isEmpty) {
      _initialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(timetableEntriesProvider.notifier)
            .setClassAndSection(
              classIdFor(firstClass),
              sectionIdFor(firstSection),
            );
      });
    } else {
      _initialized = true;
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
            message:
                'Go to "Classes & Sections" from the dashboard to add them '
                'before setting up a timetable.',
          );
        }
        _initializeSelectionIfNeeded(classes.first, sections.first);
        return _TimetableBody(classes: classes, sections: sections, days: _days);
      },
    );
  }
}

class _TimetableBody extends ConsumerWidget {
  const _TimetableBody({
    required this.classes,
    required this.sections,
    required this.days,
  });

  final List<String> classes;
  final List<String> sections;
  final List<String> days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedClassId = ref.watch(timetableClassIdProvider);
    final selectedSectionId = ref.watch(timetableSectionIdProvider);
    final selectedClass = classes.firstWhere(
      (c) => classIdFor(c) == selectedClassId,
      orElse: () => classes.first,
    );
    final selectedSection = sections.firstWhere(
      (s) => sectionIdFor(s) == selectedSectionId,
      orElse: () => sections.first,
    );
    final entriesAsync = ref.watch(timetableEntriesProvider);

    void onClassChanged(String? c) {
      if (c == null) return;
      ref
          .read(timetableEntriesProvider.notifier)
          .setClassAndSection(classIdFor(c), sectionIdFor(selectedSection));
    }

    void onSectionChanged(String? s) {
      if (s == null) return;
      ref
          .read(timetableEntriesProvider.notifier)
          .setClassAndSection(classIdFor(selectedClass), sectionIdFor(s));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedClass,
                  decoration: const InputDecoration(labelText: 'Class'),
                  items: classes
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: onClassChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedSection,
                  decoration: const InputDecoration(labelText: 'Section'),
                  items: sections
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: onSectionChanged,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: entriesAsync.when(
            loading: () => const ShimmerList(itemCount: 6),
            error: (err, _) => EmptyState(
              icon: Icons.error_outline,
              title: 'Could not load timetable',
              message: '$err',
            ),
            data: (entries) {
              if (entries.isEmpty) {
                return const EmptyState(
                  icon: Icons.schedule,
                  title: 'No timetable yet',
                  message: 'No schedule has been set up for this class.',
                );
              }
              final periods = entries.map((e) => e.period).toSet().toList()
                ..sort();
              String subjectFor(int day, int period) {
                final matches = entries.where(
                  (e) => e.day == day && e.period == period,
                );
                return matches.isEmpty ? '—' : matches.first.subject;
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: Table(
                    defaultColumnWidth: const FixedColumnWidth(72),
                    border: TableBorder.all(
                      color: AppColors.lightOutline,
                      width: 0.5,
                    ),
                    children: [
                      TableRow(
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.08),
                        ),
                        children: [
                          const _Cell(text: '', bold: true),
                          ...days.map((d) => _Cell(text: d, bold: true)),
                        ],
                      ),
                      for (final p in periods)
                        TableRow(
                          children: [
                            _Cell(text: 'P$p', bold: true),
                            for (var d = 0; d < days.length; d++)
                              _Cell(text: subjectFor(d, p)),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.text, this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 11,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          color: bold ? AppColors.primary : null,
        ),
      ),
    );
  }
}
