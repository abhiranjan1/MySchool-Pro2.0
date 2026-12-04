import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TransportShell extends StatelessWidget {
  const TransportShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      path: '/transport',
    ),
    NavDestination(
      label: 'Vehicles',
      icon: Icons.directions_bus_outlined,
      selectedIcon: Icons.directions_bus,
      path: '/transport/vehicles',
    ),
    NavDestination(
      label: 'Drivers',
      icon: Icons.person_outlined,
      selectedIcon: Icons.person,
      path: '/transport/drivers',
    ),
    NavDestination(
      label: 'Routes',
      icon: Icons.route_outlined,
      selectedIcon: Icons.route,
      path: '/transport/routes',
    ),
    NavDestination(
      label: 'GPS',
      icon: Icons.gps_fixed_outlined,
      selectedIcon: Icons.gps_fixed,
      path: '/transport/gps',
    ),
    NavDestination(
      label: 'Fuel',
      icon: Icons.local_gas_station_outlined,
      selectedIcon: Icons.local_gas_station,
      path: '/transport/fuel',
    ),
    NavDestination(
      label: 'Maintenance',
      icon: Icons.build_outlined,
      selectedIcon: Icons.build,
      path: '/transport/maintenance',
    ),
    NavDestination(
      label: 'Emergency',
      icon: Icons.emergency_outlined,
      selectedIcon: Icons.emergency,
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
