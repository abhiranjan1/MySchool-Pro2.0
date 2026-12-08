import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class LibrarianShell extends StatelessWidget {
  const LibrarianShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: FontAwesomeIcons.gaugeHigh,
      selectedIcon: FontAwesomeIcons.gaugeHigh,
      path: '/librarian',
    ),
    NavDestination(
      label: 'Books',
      icon: FontAwesomeIcons.bookOpen,
      selectedIcon: FontAwesomeIcons.bookOpen,
      path: '/librarian/books',
    ),
    NavDestination(
      label: 'Issue',
      icon: FontAwesomeIcons.rightFromBracket,
      selectedIcon: FontAwesomeIcons.rightFromBracket,
      path: '/librarian/issue',
    ),
    NavDestination(
      label: 'Return',
      icon: FontAwesomeIcons.rotateLeft,
      selectedIcon: FontAwesomeIcons.rotateLeft,
      path: '/librarian/return',
    ),
    NavDestination(
      label: 'Fines',
      icon: FontAwesomeIcons.gavel,
      selectedIcon: FontAwesomeIcons.gavel,
      path: '/librarian/fines',
    ),
    NavDestination(
      label: 'Search',
      icon: FontAwesomeIcons.magnifyingGlass,
      selectedIcon: FontAwesomeIcons.magnifyingGlass,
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
