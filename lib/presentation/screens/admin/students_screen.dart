import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/admin_login_actions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class StudentsScreen extends ConsumerStatefulWidget {
  const StudentsScreen({super.key});

  @override
  ConsumerState<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends ConsumerState<StudentsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentsAsync = ref.watch(studentListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await context.push('/admin/admission');
          // The admission form adds the student via studentListProvider
          // directly, so just make sure this list reflects it on return.
          if (context.mounted) {
            ref.read(studentListProvider.notifier).refresh();
          }
        },
        icon: const Icon(Icons.person_add),
        label: const Text('Add Student'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) =>
                  ref.read(studentListProvider.notifier).setSearchQuery(value),
              decoration: const InputDecoration(
                hintText: 'Search students...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: studentsAsync.when(
              loading: () => const ShimmerList(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 88),
              ),
              error: (error, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load students',
                message: error.toString(),
                isError: true,
                actionLabel: 'Retry',
                onAction: () =>
                    ref.read(studentListProvider.notifier).refresh(),
              ),
              data: (students) {
                if (students.isEmpty) {
                  return const EmptyState(
                    icon: Icons.groups_outlined,
                    title: 'No students found',
                    message: 'Try a different search or add a new student.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(studentListProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: students.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return _StudentTile(
                        student: student,
                        ref: ref,
                        onDelete: () async {
                          await ref
                              .read(studentListProvider.notifier)
                              .deleteStudent(student.id);
                          if (context.mounted) {
                            context.showSuccessSnackBar(
                              '${student.fullName} removed',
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

class _StudentTile extends StatelessWidget {
  const _StudentTile({
    required this.student,
    required this.onDelete,
    required this.ref,
  });

  final StudentEntity student;
  final VoidCallback onDelete;
  final WidgetRef ref;

  /// Formats a mock id like `class_10` / `section_a` into `Class 10` / `Section A`.
  String _prettify(String id) {
    final parts = id.split('_');
    if (parts.length < 2) return id.capitalizeWords();
    final label = parts.first.capitalize();
    final value = parts.sublist(1).join(' ').toUpperCase();
    return '$label $value';
  }

  @override
  Widget build(BuildContext context) {
    final active = student.isActive;
    final classLabel = _prettify(student.classId);
    final sectionLabel = student.sectionId.split('_').last.toUpperCase();

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          backgroundImage:
              (student.photoUrl != null && student.photoUrl!.isNotEmpty)
              ? NetworkImage(student.photoUrl!)
              : null,
          child: (student.photoUrl == null || student.photoUrl!.isEmpty)
              ? Text(
                  student.fullName.isNotEmpty ? student.fullName[0] : '?',
                  style: const TextStyle(color: AppColors.primary),
                )
              : null,
        ),
        // Just the name, no "· Student" suffix: on a narrow title column
        // (leading avatar + trailing status chip both eat into the
        // available width) the fixed "· Student" label's own intrinsic
        // width could exceed the whole title budget on its own, leaving
        // *negative* room for the name and overflowing by a fixed ~57px
        // regardless of how the Row/Flexible was configured - no amount of
        // Flexible/ellipsis on the name can rescue a sibling that alone is
        // wider than the available space. The label was also redundant
        // here: every row in this list is already a student, by virtue of
        // being on the Students screen.
        title: Text(
          student.fullName,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '$classLabel-$sectionLabel · Roll ${student.rollNumber ?? '—'}'
          '${student.phone != null && student.phone!.isNotEmpty ? ' · ${student.phone}' : ''}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Chip(
              label: Text(
                active ? 'Active' : 'Inactive',
                style: const TextStyle(fontSize: 11),
              ),
              backgroundColor: active
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.error.withValues(alpha: 0.12),
              labelStyle: TextStyle(
                color: active ? AppColors.success : AppColors.error,
              ),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            AdminLoginActions.menuButton(
              context: context,
              ref: ref,
              userId: student.userId,
              name: student.fullName,
              isActive: student.isActive,
              onDisabledChanged: (nowActive) => ref
                  .read(studentListProvider.notifier)
                  .updateStudent(student.copyWith(isActive: nowActive)),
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
        onTap: () => context.push('/admin/students/detail', extra: student),
      ),
    );
  }
}
