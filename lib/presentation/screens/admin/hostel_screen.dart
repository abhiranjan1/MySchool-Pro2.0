import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/hostel_room_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/hostel_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _genders = ['Boys', 'Girls'];

class HostelScreen extends ConsumerWidget {
  const HostelScreen({super.key});

  void _showAddOrEditRoomDialog(
    BuildContext context,
    WidgetRef ref, {
    HostelRoomEntity? existing,
  }) {
    final blockController = TextEditingController(text: existing?.block ?? '');
    final roomNumberController = TextEditingController(
      text: existing?.roomNumber ?? '',
    );
    final capacityController = TextEditingController(
      text: existing == null ? '4' : '${existing.capacity}',
    );
    String gender = existing?.gender ?? _genders.first;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Room' : 'Edit Room'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: blockController,
                decoration: const InputDecoration(labelText: 'Block (e.g. A)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roomNumberController,
                decoration: const InputDecoration(labelText: 'Room Number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Capacity (beds)'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: gender,
                decoration: const InputDecoration(labelText: 'For'),
                items: _genders
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setDialogState(() => gender = v ?? gender),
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
                final block = blockController.text.trim();
                final roomNumber = roomNumberController.text.trim();
                final capacity = int.tryParse(capacityController.text.trim());
                if (block.isEmpty || roomNumber.isEmpty || capacity == null ||
                    capacity <= 0) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter a block, room number, and a capacity greater than 0.',
                      ),
                    ),
                  );
                  return;
                }
                final notifier = ref.read(hostelRoomListProvider.notifier);
                if (existing == null) {
                  notifier.addRoom(
                    HostelRoomEntity(
                      id: '',
                      schoolId: ref.read(currentSchoolIdProvider),
                      block: block,
                      roomNumber: roomNumber,
                      capacity: capacity,
                      gender: gender,
                    ),
                  );
                } else {
                  notifier.editRoom(
                    existing.copyWith(
                      block: block,
                      roomNumber: roomNumber,
                      capacity: capacity,
                      gender: gender,
                    ),
                  );
                }
                Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAllocateDialog(
    BuildContext context,
    WidgetRef ref,
    HostelRoomEntity room,
    List<StudentEntity> allStudents,
  ) {
    final eligible = allStudents
        .where((s) => !room.occupantIds.contains(s.id))
        .toList();

    if (room.isFull) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This room has no free beds.')),
      );
      return;
    }

    String? selectedStudentId = eligible.isNotEmpty ? eligible.first.id : null;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Allocate Student'),
          content: eligible.isEmpty
              ? const Text('No students available to allocate.')
              : DropdownButtonFormField<String>(
                  value: selectedStudentId,
                  decoration: const InputDecoration(labelText: 'Student'),
                  isExpanded: true,
                  items: eligible
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(s.fullName, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (v) =>
                      setDialogState(() => selectedStudentId = v),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            if (eligible.isNotEmpty)
              FilledButton(
                onPressed: () async {
                  final studentId = selectedStudentId;
                  if (studentId == null) return;
                  Navigator.pop(ctx);
                  try {
                    await ref
                        .read(hostelRoomListProvider.notifier)
                        .allocate(roomId: room.id, studentId: studentId);
                  } on StateError catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  }
                },
                child: const Text('Allocate'),
              ),
          ],
        ),
      ),
    );
  }

  void _showRoomActions(
    BuildContext context,
    WidgetRef ref,
    HostelRoomEntity room,
    List<StudentEntity> students,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_add_alt_1),
              title: const Text('Allocate Student'),
              onTap: () {
                Navigator.pop(ctx);
                _showAllocateDialog(context, ref, room, students);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Room'),
              onTap: () {
                Navigator.pop(ctx);
                _showAddOrEditRoomDialog(context, ref, existing: room);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: const Text('Delete Room'),
              onTap: () async {
                Navigator.pop(ctx);
                if (room.occupantIds.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Deallocate every student from this room before deleting it.',
                      ),
                    ),
                  );
                  return;
                }
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete this room?'),
                    content: Text(
                      'Block ${room.block} · Room ${room.roomNumber} will be removed.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref
                      .read(hostelRoomListProvider.notifier)
                      .removeRoom(room.id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(hostelRoomListProvider);
    final students = ref.watch(studentListProvider).valueOrNull ?? const [];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddOrEditRoomDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Room'),
      ),
      body: roomsAsync.when(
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
              message: 'Tap "Add Room" to start managing hostel allocations.',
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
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
                const SizedBox(height: 4),
                Text(
                  'Tap a room to allocate a student, edit it, or delete it.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                ...rooms.map((r) {
                  final occupied = r.occupantIds.length;
                  return GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: EdgeInsets.zero,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _showRoomActions(context, ref, r, students),
                      child: Padding(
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
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, size: 18),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Text(
                  'Current Allocations',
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
                        trailing: IconButton(
                          icon: const Icon(Icons.person_remove_alt_1),
                          tooltip: 'Deallocate',
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Remove allocation?'),
                                content: Text(
                                  '$name will be removed from Block ${room.block} · ${room.roomNumber}.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Remove'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              await ref
                                  .read(hostelRoomListProvider.notifier)
                                  .deallocate(roomId: room.id, studentId: entry.key);
                            }
                          },
                        ),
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
