import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/hostel_room_entity.dart';
import 'package:edu_connect/presentation/providers/hostel_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HostelScreen extends ConsumerWidget {
  const HostelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(hostelRoomListProvider);
    final students = ref.watch(studentListProvider).valueOrNull ?? const [];

    return roomsAsync.when(
      loading: () => const ShimmerList(itemCount: 6),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load hostel data',
        message: '$err',
      ),
      data: (rooms) {
        if (rooms.isEmpty) {
          return const EmptyState(
            icon: Icons.bed,
            title: 'No hostel rooms yet',
            message: 'Add rooms to start managing hostel allocations.',
          );
        }

        final totalCapacity = rooms.fold<int>(0, (sum, r) => sum + r.capacity);
        final totalOccupied = rooms.fold<int>(
          0,
          (sum, r) => sum + r.occupantIds.length,
        );
        final occupancyPct = totalCapacity == 0
            ? 0
            : ((totalOccupied / totalCapacity) * 100).round();

        final allocations = <MapEntry<String, HostelRoomEntity>>[];
        for (final room in rooms) {
          for (final studentId in room.occupantIds) {
            allocations.add(MapEntry(studentId, room));
          }
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(hostelRoomListProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Rooms',
                      value: '${rooms.length}',
                      icon: Icons.bed,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Occupancy',
                      value: '$occupancyPct%',
                      icon: Icons.people,
                      trend: occupancyPct >= 90 ? 'High' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Rooms & Beds',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...rooms.map((r) {
                final occupied = r.occupantIds.length;
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Block ${r.block} · Room ${r.roomNumber}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              r.gender,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: LinearProgressIndicator(
                          value: r.capacity == 0 ? 0 : occupied / r.capacity,
                          backgroundColor: AppColors.lightOutline,
                          color: occupied >= r.capacity
                              ? AppColors.warning
                              : AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('$occupied/${r.capacity} beds'),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              Text(
                'Recent Allocations',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (allocations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No students allocated yet.'),
                )
              else
                ...allocations.map((entry) {
                  final studentMatches = students.where(
                    (s) => s.id == entry.key,
                  );
                  final name = studentMatches.isEmpty
                      ? entry.key
                      : studentMatches.first.fullName;
                  final room = entry.value;
                  return GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.12,
                        ),
                        child: Text(
                          name.isNotEmpty ? name[0] : '?',
                          style: const TextStyle(color: AppColors.primary),
                        ),
                      ),
                      title: Text(name),
                      subtitle: Text(
                        'Block ${room.block} · ${room.roomNumber}',
                      ),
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
