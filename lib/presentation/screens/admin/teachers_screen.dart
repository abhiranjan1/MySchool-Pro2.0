import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/services/storage_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/admin_login_actions.dart';
import 'package:edu_connect/core/widgets/avatar_picker_field.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/teacher_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/teacher_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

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

  Future<void> _openAddTeacherDialog() async {
    final formKey = GlobalKey<FormState>();
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final subjectController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String department = 'General';
    XFile? pickedPhoto;
    const departments = [
      'General',
      'Science',
      'Mathematics',
      'Languages',
      'Social Studies',
      'Arts & Sports',
    ];

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Add Teacher'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AvatarPickerField(
                        label: "Teacher's photo (optional)",
                        onChanged: (file) => pickedPhoto = file,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: firstNameController,
                        decoration: const InputDecoration(
                          labelText: 'First name',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: lastNameController,
                        decoration: const InputDecoration(
                          labelText: 'Last name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: subjectController,
                        decoration: const InputDecoration(
                          labelText: 'Subjects (comma separated)',
                          hintText: 'Mathematics, Physics',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: department,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                        ),
                        items: departments
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setDialogState(() => department = v ?? department),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Phone'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return 'Email is required for login';
                          if (!value.contains('@') || !value.contains('.')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Temporary password',
                          helperText: 'At least 6 characters.',
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Password must be at least 6 characters'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created != true || !mounted) return;
    final now = DateTime.now();
    final newId = 'teacher_${now.microsecondsSinceEpoch}';
    final subjects = subjectController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final fullName =
        '${firstNameController.text.trim()} ${lastNameController.text.trim()}'
            .trim();

    try {
      // Create the teacher's real login first, so the teacher record can
      // carry their actual uid instead of a placeholder — this screen
      // previously only ever created a TeacherEntity with a fake userId,
      // so nobody added here could ever actually sign in.
      final uid = await CloudFunctionsService.instance.createSchoolUser(
        role: 'teacher',
        name: fullName,
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: phoneController.text.trim().nullIfEmpty,
      );

      // The photo, if one was picked, can only be uploaded now that a real
      // uid exists — the Storage path is keyed by uid.
      String? photoUrl;
      if (pickedPhoto != null) {
        photoUrl = await StorageService.instance.uploadAvatarFile(
          schoolId: ref.read(currentSchoolIdProvider),
          userId: uid,
          file: pickedPhoto!,
        );
      }

      final teacher = TeacherEntity(
        id: newId,
        userId: uid,
        schoolId: ref.read(currentSchoolIdProvider),
        employeeId: 'EMP${now.millisecondsSinceEpoch}',
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        subjects: subjects,
        department: department,
        phone: phoneController.text.trim().nullIfEmpty,
        email: emailController.text.trim().nullIfEmpty,
        photoUrl: photoUrl,
        isActive: true,
        joiningDate: now,
      );

      await ref.read(teacherListProvider.notifier).addTeacher(teacher);
      if (!mounted) return;
      context.showSuccessSnackBar('${teacher.fullName} added — login created');
    } on CloudFunctionsUnavailable catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Could not create login: $e');
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Could not add teacher: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final teachersAsync = ref.watch(teacherListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTeacherDialog,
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
                        ref: ref,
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
  const _TeacherTile({
    required this.teacher,
    required this.onDelete,
    required this.ref,
  });

  final TeacherEntity teacher;
  final VoidCallback onDelete;
  final WidgetRef ref;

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
            backgroundImage:
                (teacher.photoUrl != null && teacher.photoUrl!.isNotEmpty)
                ? NetworkImage(teacher.photoUrl!)
                : null,
            child: (teacher.photoUrl == null || teacher.photoUrl!.isEmpty)
                ? Text(
                    teacher.fullName.isNotEmpty ? teacher.fullName[0] : '?',
                    style: const TextStyle(color: AppColors.secondary),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        teacher.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '· Teacher',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text('$subjectLabel · $experienceLabel'),
                if (teacher.phone != null && teacher.phone!.isNotEmpty)
                  Text(
                    teacher.phone!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          AdminLoginActions.menuButton(
            context: context,
            ref: ref,
            userId: teacher.userId,
            name: teacher.fullName,
            isActive: teacher.isActive,
            onDisabledChanged: (nowActive) => ref
                .read(teacherListProvider.notifier)
                .setActive(teacher, nowActive),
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
