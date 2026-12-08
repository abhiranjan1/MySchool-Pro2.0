import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class TransportShell extends StatelessWidget {
  const TransportShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: FontAwesomeIcons.gaugeHigh,
      selectedIcon: FontAwesomeIcons.gaugeHigh,
      path: '/transport',
    ),
    NavDestination(
      label: 'Vehicles',
      icon: FontAwesomeIcons.busSimple,
      selectedIcon: FontAwesomeIcons.busSimple,
      path: '/transport/vehicles',
    ),
    NavDestination(
      label: 'Drivers',
      icon: FontAwesomeIcons.idBadge,
      selectedIcon: FontAwesomeIcons.idBadge,
      path: '/transport/drivers',
    ),
    NavDestination(
      label: 'Routes',
      icon: FontAwesomeIcons.route,
      selectedIcon: FontAwesomeIcons.route,
      path: '/transport/routes',
    ),
    NavDestination(
      label: 'GPS',
      icon: FontAwesomeIcons.mapLocationDot,
      selectedIcon: FontAwesomeIcons.mapLocationDot,
      path: '/transport/gps',
    ),
    NavDestination(
      label: 'Fuel',
      icon: FontAwesomeIcons.gasPump,
      selectedIcon: FontAwesomeIcons.gasPump,
      path: '/transport/fuel',
    ),
    NavDestination(
      label: 'Maintenance',
      icon: FontAwesomeIcons.wrench,
      selectedIcon: FontAwesomeIcons.wrench,
      path: '/transport/maintenance',
    ),
    NavDestination(
      label: 'Emergency',
      icon: FontAwesomeIcons.triangleExclamation,
      selectedIcon: FontAwesomeIcons.triangleExclamation,
      path: '/transport/emergency',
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
      headerSubtitle: 'Transport Portal',
      destinations: destinations,
      child: child,
    );
  }
}
