import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Admin navigation shell with extended destinations.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      path: '/admin',
    ),
    NavDestination(
      label: 'Students',
      icon: Icons.people_outline,
      selectedIcon: Icons.people,
      path: '/admin/students',
    ),
    NavDestination(
      label: 'Teachers',
      icon: Icons.school_outlined,
      selectedIcon: Icons.school,
      path: '/admin/teachers',
    ),
    NavDestination(
      label: 'Attendance',
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
      path: '/admin/attendance',
    ),
    NavDestination(
      label: 'Fees',
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments,
      path: '/admin/fees',
    ),
    NavDestination(
      label: 'Notices',
      icon: Icons.campaign_outlined,
      selectedIcon: Icons.campaign,
      path: '/admin/notices',
    ),
    NavDestination(
      label: 'Reports',
      icon: Icons.assessment_outlined,
      selectedIcon: Icons.assessment,
      path: '/admin/reports',
    ),
    NavDestination(
      label: 'Exams',
      icon: Icons.quiz_outlined,
      selectedIcon: Icons.quiz,
      path: '/admin/exams',
    ),
    NavDestination(
      label: 'Transport',
      icon: Icons.directions_bus_outlined,
      selectedIcon: Icons.directions_bus,
      path: '/admin/transport',
    ),
    NavDestination(
      label: 'Library',
      icon: Icons.local_library_outlined,
      selectedIcon: Icons.local_library,
      path: '/admin/library',
    ),
    NavDestination(
      label: 'Hostel',
      icon: Icons.hotel_outlined,
      selectedIcon: Icons.hotel,
      path: '/admin/hostel',
    ),
    NavDestination(
      label: 'Staff',
      icon: Icons.badge_outlined,
      selectedIcon: Icons.badge,
      path: '/admin/staff',
    ),
    NavDestination(
      label: 'Timetable',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      path: '/admin/timetable',
    ),
    NavDestination(
      label: 'Homework',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
      path: '/admin/homework',
    ),
    NavDestination(
      label: 'Events',
      icon: Icons.event_outlined,
      selectedIcon: Icons.event,
      path: '/admin/events',
    ),
    NavDestination(
      label: 'Analytics',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights,
      path: '/admin/analytics',
    ),
    NavDestination(
      label: 'Admission',
      icon: Icons.how_to_reg_outlined,
      selectedIcon: Icons.how_to_reg,
      path: '/admin/admission',
    ),
    NavDestination(
      label: 'Certificates',
      icon: Icons.verified_outlined,
      selectedIcon: Icons.verified,
      path: '/admin/certificates',
    ),
    NavDestination(
      label: 'Parents',
      icon: Icons.family_restroom_outlined,
      selectedIcon: Icons.family_restroom,
      path: '/admin/parents',
    ),
    NavDestination(
      label: 'Inventory',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      path: '/admin/inventory',
    ),
    NavDestination(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      path: '/admin/settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final title = _titleForLocation(location);

    return RoleShellScaffold(
      title: title,
      headerSubtitle: 'Admin Portal',
      destinations: destinations,
      child: child,
    );
  }
}

String _titleForLocation(String location) {
  for (final d in AdminShell.destinations) {
    if (location == d.path || location.startsWith('${d.path}/')) {
      return d.label;
    }
  }
  return 'Admin';
}
