import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/timetable_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _classOptions = {'10-A': (MockData.class10Id, MockData.sectionAId)};

class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedClass = ref.watch(timetableClassIdProvider);
    final selectedLabel = _classOptions.entries
        .firstWhere(
          (e) => e.value.$1 == selectedClass,
          orElse: () => _classOptions.entries.first,
        )
        .key;
    final entriesAsync = ref.watch(timetableEntriesProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            value: selectedLabel,
            decoration: const InputDecoration(labelText: 'Class'),
            items: _classOptions.keys
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (label) {
              if (label == null) return;
              final ids = _classOptions[label]!;
              ref.read(timetableEntriesProvider.notifier).setClass(ids.$1);
            },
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
                          ..._days.map((d) => _Cell(text: d, bold: true)),
                        ],
                      ),
                      for (final p in periods)
                        TableRow(
                          children: [
                            _Cell(text: 'P$p', bold: true),
                            for (var d = 0; d < _days.length; d++)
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
