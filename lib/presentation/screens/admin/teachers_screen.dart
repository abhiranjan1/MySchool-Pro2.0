import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/teacher_entity.dart';
import 'package:edu_connect/presentation/providers/teacher_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TeachersScreen extends ConsumerStatefulWidget {
  const TeachersScreen({super.key});

  @override
  ConsumerState<TeachersScreen> createState() => _TeachersScreenState();
}

class _TeachersScreenState extends ConsumerState<TeachersScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teachersAsync = ref.watch(teacherListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.showSnackBar('Add Teacher form coming soon');
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Add Teacher'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) =>
                  ref.read(teacherListProvider.notifier).setSearchQuery(value),
              decoration: const InputDecoration(
                hintText: 'Search teachers...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: teachersAsync.when(
              loading: () => const ShimmerList(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 88),
              ),
              error: (error, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load teachers',
                message: error.toString(),
                isError: true,
                actionLabel: 'Retry',
                onAction: () =>
                    ref.read(teacherListProvider.notifier).refresh(),
              ),
              data: (teachers) {
                if (teachers.isEmpty) {
                  return const EmptyState(
                    icon: Icons.school_outlined,
                    title: 'No teachers found',
                    message: 'Try a different search or add a new teacher.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(teacherListProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: teachers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final teacher = teachers[index];
                      return _TeacherTile(
                        teacher: teacher,
                        onDelete: () async {
                          await ref
                              .read(teacherListProvider.notifier)
                              .deleteTeacher(teacher.id);
                          if (context.mounted) {
                            context.showSuccessSnackBar(
                              '${teacher.fullName} removed',
                            );
                          }
                        },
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

class _TeacherTile extends StatelessWidget {
  const _TeacherTile({required this.teacher, required this.onDelete});

  final TeacherEntity teacher;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subjectLabel = teacher.subjects.isNotEmpty
        ? teacher.subjects.join(', ')
        : 'General';
    final experienceYears =
        DateTime.now().difference(teacher.joiningDate).inDays ~/ 365;
    final experienceLabel = experienceYears < 1
        ? 'Joined this year'
        : '$experienceYears yr${experienceYears == 1 ? '' : 's'} experience';

    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
            child: Text(
              teacher.fullName.isNotEmpty ? teacher.fullName[0] : '?',
              style: const TextStyle(color: AppColors.secondary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text('$subjectLabel · $experienceLabel'),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'delete', child: Text('Remove')),
            ],
          ),
        ],
      ),
    );
  }
}
