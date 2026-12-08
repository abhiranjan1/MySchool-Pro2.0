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
      icon: FontAwesomeIcons.gaugeHigh.data,
      selectedIcon: FontAwesomeIcons.gaugeHigh.data,
      path: '/librarian',
    ),
    NavDestination(
      label: 'Books',
      icon: FontAwesomeIcons.bookOpen.data,
      selectedIcon: FontAwesomeIcons.bookOpen.data,
      path: '/librarian/books',
    ),
    NavDestination(
      label: 'Issue',
      icon: FontAwesomeIcons.rightFromBracket.data,
      selectedIcon: FontAwesomeIcons.rightFromBracket.data,
      path: '/librarian/issue',
    ),
    NavDestination(
      label: 'Return',
      icon: FontAwesomeIcons.rotateLeft.data,
      selectedIcon: FontAwesomeIcons.rotateLeft.data,
      path: '/librarian/return',
    ),
    NavDestination(
      label: 'Fines',
      icon: FontAwesomeIcons.gavel.data,
      selectedIcon: FontAwesomeIcons.gavel.data,
      path: '/librarian/fines',
    ),
    NavDestination(
      label: 'Search',
      icon: FontAwesomeIcons.magnifyingGlass.data,
      selectedIcon: FontAwesomeIcons.magnifyingGlass.data,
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
