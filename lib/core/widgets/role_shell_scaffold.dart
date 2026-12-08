import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/services/storage_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/responsive_layout.dart';
import 'package:edu_connect/data/datasources/remote/auth_remote_datasource.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';
import 'package:edu_connect/domain/entities/user_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/notice_provider.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.path,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String path;
}

/// Shared adaptive shell: NavigationRail on tablet, Drawer + BottomNav on phone.
class RoleShellScaffold extends ConsumerWidget {
  const RoleShellScaffold({
    super.key,
    required this.child,
    required this.destinations,
    required this.title,
    this.headerSubtitle,
  });

  final Widget child;
  final List<NavDestination> destinations;
  final String title;
  final String? headerSubtitle;

  int _selectedIndex(String location) {
    var index = 0;
    var bestMatch = -1;
    for (var i = 0; i < destinations.length; i++) {
      final path = destinations[i].path;
      if (location == path || location.startsWith('$path/')) {
        if (path.length > bestMatch) {
          bestMatch = path.length;
          index = i;
        }
      }
    }
    return index;
  }

  void _onTap(BuildContext context, int index) {
    context.go(destinations[index].path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();
    final selected = _selectedIndex(location);
    final user = ref.watch(currentUserProvider);
    final isWide = isTablet(context);

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            // Destination lists here can run to 8-10+ items (e.g. the admin
            // role). NavigationRail sizes itself to its natural content
            // height and does not scroll on its own, so with a leading
            // brand header + many destinations + a trailing user menu, it
            // reliably overflows on anything shorter than a tall desktop
            // window ("RenderFlex overflowed ... NavigationRail"). Wrapping
            // it in a scroll view (the standard workaround for this known
            // NavigationRail limitation) lets it scroll instead of
            // overflowing when content doesn't fit the available height.
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: NavigationRail(
                        extended: isDesktop(context),
                        selectedIndex: selected,
                        onDestinationSelected: (i) => _onTap(context, i),
                        leading: _BrandHeader(
                          compact: !isDesktop(context),
                          subtitle: headerSubtitle,
                        ),
                        trailing: Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _UserMenu(user: user),
                            ),
                          ),
                        ),
                        destinations: destinations
                            .map(
                              (d) => NavigationRailDestination(
                                icon: Icon(d.icon),
                                selectedIcon: Icon(d.selectedIcon),
                                label: Text(d.label),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _ShellBody(title: title, child: child),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: Icon(FontAwesomeIcons.bell.data),
            tooltip: 'Notifications',
            onPressed: () => _showNotificationsSheet(context),
          ),
          _UserMenu(user: user),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              _BrandHeader(subtitle: headerSubtitle),
              Expanded(
                child: ListView(
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      ListTile(
                        leading: Icon(
                          i == selected
                              ? destinations[i].selectedIcon
                              : destinations[i].icon,
                          color: i == selected ? AppColors.primary : null,
                        ),
                        title: Text(destinations[i].label),
                        selected: i == selected,
                        onTap: () {
                          Navigator.pop(context);
                          _onTap(context, i);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected.clamp(0, 4),
        onDestinationSelected: (i) => _onTap(context, i),
        destinations: destinations
            .take(5)
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

/// Opens the shared notifications panel (recent, non-expired notices) as a
/// bottom sheet. Every role already has real, Firestore-backed notices via
/// [noticeListProvider], so the bell icon reuses that instead of inventing a
/// separate notification-feed entity/backend.
void _showNotificationsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _NotificationsSheet(),
  );
}

class _NotificationsSheet extends ConsumerWidget {
  const _NotificationsSheet();

  Color _priorityColor(NoticePriority priority) => switch (priority) {
    NoticePriority.urgent => AppColors.error,
    NoticePriority.high => AppColors.warning,
    NoticePriority.normal => AppColors.primary,
    NoticePriority.low => AppColors.lightOnSurfaceVariant,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticeListProvider);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'Notifications',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            Flexible(
              child: noticesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: EmptyState(
                    icon: FontAwesomeIcons.circleExclamation.data,
                    title: 'Could not load notifications',
                    message: '$error',
                    isError: true,
                  ),
                ),
                data: (notices) {
                  if (notices.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: EmptyState(
                        icon: FontAwesomeIcons.bellSlash.data,
                        title: 'No notifications',
                        message: "You're all caught up.",
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                    itemCount: notices.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final notice = notices[index];
                      return ListTile(
                        leading: Icon(
                          notice.isPinned
                              ? FontAwesomeIcons.thumbtack.data
                              : FontAwesomeIcons.bell.data,
                          color: _priorityColor(notice.priority),
                        ),
                        title: Text(
                          notice.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${notice.body}\n${DateFormat('MMM d, yyyy · h:mm a').format(notice.publishedAt)}',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        isThreeLine: true,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShellBody extends StatelessWidget {
  const _ShellBody({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// Shows the signed-in user's own school branding (logo + name) once a
/// school is resolved for them, falling back to the default EduConnect mark
/// for the Super Admin (no single school) or while it loads/fails.
class _BrandHeader extends ConsumerWidget {
  const _BrandHeader({this.compact = false, this.subtitle});

  final bool compact;
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schoolAsync = ref.watch(currentSchoolProvider);
    final school = schoolAsync.asData?.value;
    final hasLogo = school?.logoUrl != null && school!.logoUrl!.isNotEmpty;
    final brandName = school?.name ?? AppConstants.appName;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: compact ? 40 : 48,
            height: compact ? 40 : 48,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: hasLogo
                  ? null
                  : const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: hasLogo
                ? Image.network(
                    school.logoUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      FontAwesomeIcons.school.data,
                      color: Colors.white,
                      size: 24,
                    ),
                  )
                : Icon(
                    school == null
                        ? FontAwesomeIcons.school.data
                        : FontAwesomeIcons.building.data,
                    color: Colors.white,
                    size: 24,
                  ),
          ),
          if (!compact) ...[
            const SizedBox(width: 12),
            // Deliberately NOT an Expanded/Flexible child: this Row sits
            // inside NavigationRail's `leading` slot, which measures its
            // intrinsic width by giving it unbounded width constraints.
            // A flex child (Expanded/Flexible) in a Row under unbounded
            // width constraints throws "RenderFlex children have non-zero
            // flex but incoming width constraints are unbounded" and wedges
            // the whole render tree (blank screen that never recovers) -
            // this hit every role dashboard at desktop/tablet widths.
            // A fixed max-width ConstrainedBox gives the Column a concrete
            // width to work with either way.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    brandName,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UserMenu extends ConsumerStatefulWidget {
  const _UserMenu({this.user});

  final UserEntity? user;

  @override
  ConsumerState<_UserMenu> createState() => _UserMenuState();
}

class _UserMenuState extends ConsumerState<_UserMenu> {
  bool _uploadingPhoto = false;

  Future<void> _changePhoto() async {
    final user = widget.user;
    if (user == null) return;

    if (AppConstants.useDemoMode || !StorageService.instance.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Profile photo upload needs a configured Firebase project — '
            'not available in demo mode.',
          ),
        ),
      );
      return;
    }

    setState(() => _uploadingPhoto = true);
    final url = await StorageService.instance.pickAndUploadAvatar(
      schoolId: user.schoolId ?? 'school_001',
      userId: user.id,
    );
    if (!mounted) return;
    setState(() => _uploadingPhoto = false);

    if (url != null) {
      ref.read(authProvider.notifier).updatePhotoUrl(url);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile photo updated')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final photoUrl = user?.photoUrl;

    return PopupMenuButton<String>(
      icon: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.15),
        backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
            ? NetworkImage(photoUrl)
            : null,
        child: _uploadingPhoto
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : (photoUrl == null || photoUrl.isEmpty)
            ? Text(
                (user?.displayName ?? 'U').substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              )
            : null,
      ),
      onSelected: (value) {
        if (value == 'logout') {
          ref.read(authProvider.notifier).logout();
          context.go('/login');
        } else if (value == 'photo') {
          _changePhoto();
        } else if (value == 'password') {
          showDialog<void>(
            context: context,
            builder: (_) => const _ChangePasswordDialog(),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(user?.displayName ?? 'User'),
              if (user?.role != null)
                Text(
                  user!.role.displayName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.lightOnSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'photo',
          child: Row(
            children: [
              Icon(FontAwesomeIcons.camera.data, size: 18),
              const SizedBox(width: 12),
              const Text('Change photo'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'password',
          child: Row(
            children: [
              Icon(FontAwesomeIcons.lock.data, size: 18),
              const SizedBox(width: 12),
              const Text('Change password'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(FontAwesomeIcons.rightFromBracket.data, size: 18),
              const SizedBox(width: 12),
              const Text('Sign out'),
            ],
          ),
        ),
      ],
    );
  }
}

/// Self-service "change my own password" dialog, available from every
/// role's account menu (not just admin-level ones) via [RoleShellScaffold].
class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog();

  @override
  ConsumerState<_ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState
    extends ConsumerState<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).changePassword(
            currentPassword: _currentController.text,
            newPassword: _newController.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully')),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not change password: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: AppColors.error)),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _currentController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current password',
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _newController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New password',
                  helperText: 'At least 6 characters.',
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm new password',
                ),
                validator: (v) => (v != _newController.text)
                    ? 'Passwords do not match'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Change Password'),
        ),
      ],
    );
  }
}
