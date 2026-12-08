import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class SuperAdminShell extends StatelessWidget {
  const SuperAdminShell({super.key, required this.child});

  final Widget child;

  static final destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: FontAwesomeIcons.gaugeHigh.data,
      selectedIcon: FontAwesomeIcons.gaugeHigh.data,
      path: '/super-admin',
    ),
    NavDestination(
      label: 'Schools',
      icon: FontAwesomeIcons.city.data,
      selectedIcon: FontAwesomeIcons.city.data,
      path: '/super-admin/schools',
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
      headerSubtitle: 'Platform Control',
      destinations: destinations,
      child: child,
    );
  }
}
