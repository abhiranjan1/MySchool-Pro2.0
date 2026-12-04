import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/responsive_layout.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
                              child: _UserMenu(userName: user?.displayName),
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
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          _UserMenu(userName: user?.displayName),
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

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({this.compact = false, this.subtitle});

  final bool compact;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: compact ? 40 : 48,
            height: compact ? 40 : 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.school, color: Colors.white, size: 24),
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
                    AppConstants.appName,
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

class _UserMenu extends ConsumerWidget {
  const _UserMenu({this.userName});

  final String? userName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.15),
        child: Text(
          (userName ?? 'U').substring(0, 1).toUpperCase(),
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      onSelected: (value) {
        if (value == 'logout') {
          ref.read(authProvider.notifier).logout();
          context.go('/login');
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(enabled: false, child: Text(userName ?? 'User')),
        const PopupMenuItem(value: 'logout', child: Text('Sign out')),
      ],
    );
  }
}
