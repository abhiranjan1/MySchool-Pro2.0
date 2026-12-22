import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/services/storage_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/admin_login_actions.dart';
import 'package:edu_connect/core/widgets/avatar_picker_field.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/staff_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/staff_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Non-teaching staff who need their own login (an accountant, librarian or
/// transport manager, each with their own dashboard) all map onto one of
/// these three — the backend's createSchoolUser accepts a generic 'staff'
/// role too, but nothing in the app routes a plain 'staff' login anywhere,
/// so this screen only ever creates one of these three concrete logins.
const _staffLoginRoles = <(String loginRole, String label)>[
  ('accountant', 'Accountant'),
  ('librarian', 'Librarian'),
  ('transportManager', 'Transport Manager'),
];

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  String _roleFilter = 'All';

  Future<void> _openAddStaffDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final departmentController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String loginRole = _staffLoginRoles.first.$1;
    XFile? pickedPhoto;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Add Staff'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AvatarPickerField(
                        label: "Staff's photo (optional)",
                        onChanged: (file) => pickedPhoto = file,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: 'Full name'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: loginRole,
                        decoration: const InputDecoration(labelText: 'Role'),
                        items: _staffLoginRoles
                            .map(
                              (r) => DropdownMenuItem(
                                value: r.$1,
                                child: Text(r.$2),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setDialogState(() => loginRole = v ?? loginRole),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: departmentController,
                        decoration: const InputDecoration(
                          labelText: 'Department (optional)',
                          hintText: 'e.g. Front Office, Finance',
                        ),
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
    final roleLabel = _staffLoginRoles
        .firstWhere((r) => r.$1 == loginRole)
        .$2;

    try {
      final uid = await CloudFunctionsService.instance.createSchoolUser(
        role: loginRole,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: phoneController.text.trim().isEmpty
            ? null
            : phoneController.text.trim(),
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

      final now = DateTime.now();
      final staff = StaffEntity(
        id: 'staff_${now.microsecondsSinceEpoch}',
        schoolId: ref.read(currentSchoolIdProvider),
        name: nameController.text.trim(),
        role: roleLabel,
        department: departmentController.text.trim().isEmpty
            ? roleLabel
            : departmentController.text.trim(),
        isActive: true,
        userId: uid,
        phone: phoneController.text.trim().isEmpty
            ? null
            : phoneController.text.trim(),
        email: emailController.text.trim(),
        photoUrl: photoUrl,
      );
      await ref.read(staffListProvider.notifier).addStaff(staff);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${staff.name} added — login created')),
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
      ).showSnackBar(SnackBar(content: Text('Could not add staff: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(staffListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddStaffDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Staff'),
      ),
      body: staffAsync.when(
        loading: () => const ShimmerList(itemCount: 5),
        error: (err, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load staff',
          message: '$err',
        ),
        data: (staff) {
        if (staff.isEmpty) {
          return const EmptyState(
            icon: Icons.badge,
            title: 'No staff records yet',
            message: 'Add non-teaching staff to see them here.',
          );
        }

        final roles = ['All', ...staff.map((s) => s.role).toSet()];
        final filtered = _roleFilter == 'All'
            ? staff
            : staff.where((s) => s.role == _roleFilter).toList();
        final activeCount = staff
            .where((s) => s.isActive && !s.isOnLeave)
            .length;
        final onLeaveCount = staff.where((s) => s.isOnLeave).length;

        return RefreshIndicator(
          onRefresh: () => ref.read(staffListProvider.notifier).refresh(),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Active',
                        value: '$activeCount',
                        icon: Icons.person,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'On Leave',
                        value: '$onLeaveCount',
                        icon: Icons.beach_access,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: roles.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final role = roles.elementAt(i);
                    final selected = role == _roleFilter;
                    return FilterChip(
                      label: Text(role),
                      selected: selected,
                      onSelected: (_) => setState(() => _roleFilter = role),
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final s = filtered[i];
                    final onLeave = s.isOnLeave;
                    final statusLabel = onLeave
                        ? 'On Leave'
                        : (s.isActive ? 'Active' : 'Inactive');
                    return GlassCard(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: AppColors.secondary.withValues(
                            alpha: 0.12,
                          ),
                          backgroundImage:
                              (s.photoUrl != null && s.photoUrl!.isNotEmpty)
                              ? NetworkImage(s.photoUrl!)
                              : null,
                          child: (s.photoUrl == null || s.photoUrl!.isEmpty)
                              ? Text(
                                  s.name.isNotEmpty ? s.name[0] : '?',
                                  style: const TextStyle(
                                    color: AppColors.secondary,
                                  ),
                                )
                              : null,
                        ),
                        // Wrapped in FittedBox: unlike students_screen.dart's
                        // "· Student" (dropped entirely - it was redundant on
                        // a screen that's already all students), the role
                        // here genuinely varies per staff member and is worth
                        // keeping. A Row with Flexible+ellipsis still
                        // overflowed (RenderFlex overflow) whenever the fixed
                        // "· <role>" text alone was wider than the whole
                        // title budget (leading avatar + trailing menu button
                        // both eat into it), leaving no room for the name at
                        // all. FittedBox(scaleDown) instead measures the Row
                        // unconstrained and shrinks the whole thing down to
                        // fit, so long name+role combinations shrink together
                        // instead of overflowing.
                        title: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(s.name, overflow: TextOverflow.ellipsis),
                              const SizedBox(width: 6),
                              Text(
                                '· ${s.role}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.lightOnSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        subtitle: Text(
                          s.phone != null && s.phone!.isNotEmpty
                              ? s.phone!
                              : s.department,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Chip(
                              label: Text(
                                statusLabel,
                                style: const TextStyle(fontSize: 11),
                              ),
                              backgroundColor: onLeave
                                  ? AppColors.warning.withValues(alpha: 0.12)
                                  : AppColors.success.withValues(alpha: 0.12),
                            ),
                            AdminLoginActions.menuButton(
                              context: context,
                              ref: ref,
                              userId: s.userId,
                              name: s.name,
                              isActive: s.isActive,
                              onDisabledChanged: (nowActive) => ref
                                  .read(staffListProvider.notifier)
                                  .setActive(s, nowActive),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
        },
      ),
    );
  }
}
