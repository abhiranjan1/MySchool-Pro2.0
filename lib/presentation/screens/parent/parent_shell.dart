import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ParentShell extends StatelessWidget {
  const ParentShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      path: '/parent',
    ),
    NavDestination(
      label: 'Attendance',
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
      path: '/parent/attendance',
    ),
    NavDestination(
      label: 'Fees',
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments,
      path: '/parent/fees',
    ),
    NavDestination(
      label: 'Homework',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
      path: '/parent/homework',
    ),
    NavDestination(
      label: 'Results',
      icon: Icons.emoji_events_outlined,
      selectedIcon: Icons.emoji_events,
      path: '/parent/results',
    ),
    NavDestination(
      label: 'Bus',
      icon: Icons.directions_bus_outlined,
      selectedIcon: Icons.directions_bus,
      path: '/parent/bus',
    ),
    NavDestination(
      label: 'Chat',
      icon: Icons.chat_outlined,
      selectedIcon: Icons.chat,
      path: '/parent/chat',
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
      headerSubtitle: 'Parent Portal',
      destinations: destinations,
      child: child,
    );
  }
}
