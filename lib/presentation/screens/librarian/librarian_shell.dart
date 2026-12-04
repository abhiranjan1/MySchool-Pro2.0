import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LibrarianShell extends StatelessWidget {
  const LibrarianShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      path: '/librarian',
    ),
    NavDestination(
      label: 'Books',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
      path: '/librarian/books',
    ),
    NavDestination(
      label: 'Issue',
      icon: Icons.output_outlined,
      selectedIcon: Icons.output,
      path: '/librarian/issue',
    ),
    NavDestination(
      label: 'Return',
      icon: Icons.input_outlined,
      selectedIcon: Icons.input,
      path: '/librarian/return',
    ),
    NavDestination(
      label: 'Fines',
      icon: Icons.gavel_outlined,
      selectedIcon: Icons.gavel,
      path: '/librarian/fines',
    ),
    NavDestination(
      label: 'Search',
      icon: Icons.search_outlined,
      selectedIcon: Icons.search,
      path: '/librarian/search',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final title = destinations
        .firstWhere(
          (d) => location == d.path || location.startsWith('${d.path}/'),
          orElse: () => destinations.first,
        )
        .label;

    return RoleShellScaffold(
      title: title,
      headerSubtitle: 'Library Portal',
      destinations: destinations,
      child: child,
    );
  }
}
