import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/event_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

IconData _iconForType(String type) => switch (type) {
  'holiday' => Icons.flag,
  'sports' => Icons.sports_soccer,
  'cultural' => Icons.celebration,
  'seminar' => Icons.groups,
  _ => Icons.science,
};

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventListProvider);

    return eventsAsync.when(
      loading: () => const ShimmerList(itemCount: 5),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load events',
        message: '$err',
      ),
      data: (events) {
        if (events.isEmpty) {
          return const EmptyState(
            icon: Icons.event,
            title: 'No events yet',
            message: 'School events and holidays will appear here.',
          );
        }

        final now = DateTime.now();
        final thisMonth = events
            .where(
              (e) => e.startAt.year == now.year && e.startAt.month == now.month,
            )
            .length;
        final totalRegistrations = events.fold<int>(
          0,
          (sum, e) => sum + e.registrationCount,
        );
        final sorted = [...events]
          ..sort((a, b) => a.startAt.compareTo(b.startAt));

        return RefreshIndicator(
          onRefresh: () => ref.read(eventListProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'This Month',
                      value: '$thisMonth',
                      icon: Icons.event,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Registrations',
                      value: '$totalRegistrations',
                      icon: Icons.how_to_reg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                DateFormat('MMMM yyyy').format(now),
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...sorted.map((e) {
                final isHoliday = e.type == 'holiday';
                final color = isHoliday ? AppColors.accent : AppColors.primary;
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              DateFormat('d').format(e.startAt),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                            Text(
                              DateFormat('MMM').format(e.startAt),
                              style: TextStyle(fontSize: 10, color: color),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              isHoliday ? 'Holiday' : 'Event',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(_iconForType(e.type), color: color),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
