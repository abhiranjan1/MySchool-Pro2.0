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
      icon: FontAwesomeIcons.gaugeHigh.data,
      selectedIcon: FontAwesomeIcons.gaugeHigh.data,
      path: '/transport',
    ),
    NavDestination(
      label: 'Vehicles',
      icon: FontAwesomeIcons.busSimple.data,
      selectedIcon: FontAwesomeIcons.busSimple.data,
      path: '/transport/vehicles',
    ),
    NavDestination(
      label: 'Drivers',
      icon: FontAwesomeIcons.idBadge.data,
      selectedIcon: FontAwesomeIcons.idBadge.data,
      path: '/transport/drivers',
    ),
    NavDestination(
      label: 'Routes',
      icon: FontAwesomeIcons.route.data,
      selectedIcon: FontAwesomeIcons.route.data,
      path: '/transport/routes',
    ),
    NavDestination(
      label: 'GPS',
      icon: FontAwesomeIcons.mapLocationDot.data,
      selectedIcon: FontAwesomeIcons.mapLocationDot.data,
      path: '/transport/gps',
    ),
    NavDestination(
      label: 'Fuel',
      icon: FontAwesomeIcons.gasPump.data,
      selectedIcon: FontAwesomeIcons.gasPump.data,
      path: '/transport/fuel',
    ),
    NavDestination(
      label: 'Maintenance',
      icon: FontAwesomeIcons.wrench.data,
      selectedIcon: FontAwesomeIcons.wrench.data,
      path: '/transport/maintenance',
    ),
    NavDestination(
      label: 'Emergency',
      icon: FontAwesomeIcons.triangleExclamation.data,
      selectedIcon: FontAwesomeIcons.triangleExclamation.data,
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
