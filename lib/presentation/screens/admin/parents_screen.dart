import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/services/storage_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/admin_login_actions.dart';
import 'package:edu_connect/core/widgets/avatar_picker_field.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/parent_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/parent_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

class ParentsScreen extends ConsumerStatefulWidget {
  const ParentsScreen({super.key});

  @override
  ConsumerState<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends ConsumerState<ParentsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _childLabels(List<String> childrenIds) {
    final students = ref.read(studentListProvider).valueOrNull ?? const [];
    return childrenIds.map((id) {
      final matches = students.where((s) => s.id == id);
      if (matches.isEmpty) return id;
      final s = matches.first;
      return '${s.fullName} · ${s.classId}';
    }).toList();
  }

  Future<void> _addParent() async {
    final students = ref.read(studentListProvider).valueOrNull ?? const [];
    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admit a student first, then add their parent.')),
      );
      return;
    }

    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();
    StudentEntity? selectedStudent = students.first;
    final formKey = GlobalKey<FormState>();
    XFile? pickedPhoto;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Parent'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AvatarPickerField(
                    label: "Parent's photo (optional)",
                    onChanged: (file) => pickedPhoto = file,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<StudentEntity>(
                    initialValue: selectedStudent,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Child (student)'),
                    items: students
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(
                              '${s.fullName} · ${s.classId}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setDialogState(() => selectedStudent = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Parent's name"),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: "Parent's email"),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return 'Required';
                      if (!value.contains('@') || !value.contains('.')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Phone (optional)'),
                    keyboardType: TextInputType.phone,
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
                        ? 'At least 6 characters'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                Navigator.pop(context, true);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (result != true || selectedStudent == null || !mounted) return;
    final student = selectedStudent!;

    try {
      final schoolId = ref.read(currentSchoolIdProvider);
      final uid = await CloudFunctionsService.instance.createSchoolUser(
        role: 'parent',
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: phoneController.text.trim(),
      );

      // The photo, if one was picked, can only be uploaded now that a real
      // uid exists — the Storage path is keyed by uid.
      String? photoUrl;
      if (pickedPhoto != null) {
        photoUrl = await StorageService.instance.uploadAvatarFile(
          schoolId: schoolId,
          userId: uid,
          file: pickedPhoto!,
        );
      }

      final nameParts = nameController.text.trim().split(' ');
      final parentId = 'parent_$uid';
      await ref.read(parentRepositoryProvider).createParent(
            ParentEntity(
              id: parentId,
              userId: uid,
              schoolId: schoolId,
              firstName: nameParts.first,
              lastName: nameParts.length > 1
                  ? nameParts.sublist(1).join(' ')
                  : '',
              phone: phoneController.text.trim().isEmpty
                  ? null
                  : phoneController.text.trim(),
              email: emailController.text.trim(),
              childrenIds: [student.id],
              photoUrl: photoUrl,
              isActive: true,
            ),
          );

      await ref.read(studentListProvider.notifier).updateStudent(
            student.copyWith(parentIds: [...student.parentIds, parentId]),
          );

      ref.invalidate(parentListProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${nameController.text.trim()} added as ${student.fullName}\'s parent',
          ),
        ),
      );
    } on CloudFunctionsUnavailable catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not create login: $e')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not add parent: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final parentsAsync = ref.watch(parentListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addParent,
        icon: const Icon(Icons.add),
        label: const Text('Add Parent'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) =>
                  ref.read(parentListProvider.notifier).setSearchQuery(v),
              decoration: const InputDecoration(
                hintText: 'Search parents...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: parentsAsync.when(
              loading: () => const ShimmerList(itemCount: 4),
              error: (err, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load parents',
                message: '$err',
              ),
              data: (parents) {
                if (parents.isEmpty) {
                  return const EmptyState(
                    icon: Icons.family_restroom,
                    title: 'No parents found',
                    message: 'Try a different search, or tap "Add Parent".',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: parents.length,
                  itemBuilder: (_, i) {
                    final p = parents[i];
                    final children = _childLabels(p.childrenIds);
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppColors.roleParent.withValues(
                            alpha: 0.12,
                          ),
                          backgroundImage:
                              (p.photoUrl != null && p.photoUrl!.isNotEmpty)
                              ? NetworkImage(p.photoUrl!)
                              : null,
                          child: (p.photoUrl == null || p.photoUrl!.isEmpty)
                              ? const Icon(
                                  Icons.family_restroom,
                                  color: AppColors.roleParent,
                                  size: 20,
                                )
                              : null,
                        ),
                        title: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                p.fullName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '· Parent',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.lightOnSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        trailing: AdminLoginActions.menuButton(
                          context: context,
                          ref: ref,
                          userId: p.userId,
                          name: p.fullName,
                          isActive: p.isActive,
                          onDisabledChanged: (nowActive) => ref
                              .read(parentListProvider.notifier)
                              .setActive(p, nowActive),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (p.email != null && p.email!.isNotEmpty)
                              Text(
                                p.email!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            if (p.phone != null && p.phone!.isNotEmpty)
                              Text(
                                p.phone!,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: children
                                  .map(
                                    (c) => Chip(
                                      label: Text(
                                        c,
                                        style: const TextStyle(fontSize: 10),
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
