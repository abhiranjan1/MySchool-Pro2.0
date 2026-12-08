import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

/// Admin navigation shell with extended destinations.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: FontAwesomeIcons.gaugeHigh,
      selectedIcon: FontAwesomeIcons.gaugeHigh,
      path: '/admin',
    ),
    NavDestination(
      label: 'Students',
      icon: FontAwesomeIcons.userGraduate,
      selectedIcon: FontAwesomeIcons.userGraduate,
      path: '/admin/students',
    ),
    NavDestination(
      label: 'Teachers',
      icon: FontAwesomeIcons.chalkboardUser,
      selectedIcon: FontAwesomeIcons.chalkboardUser,
      path: '/admin/teachers',
    ),
    NavDestination(
      label: 'Attendance',
      icon: FontAwesomeIcons.clipboardCheck,
      selectedIcon: FontAwesomeIcons.clipboardCheck,
      path: '/admin/attendance',
    ),
    NavDestination(
      label: 'Fees',
      icon: FontAwesomeIcons.moneyBillWave,
      selectedIcon: FontAwesomeIcons.moneyBillWave,
      path: '/admin/fees',
    ),
    NavDestination(
      label: 'Notices',
      icon: FontAwesomeIcons.bullhorn,
      selectedIcon: FontAwesomeIcons.bullhorn,
      path: '/admin/notices',
    ),
    NavDestination(
      label: 'Reports',
      icon: FontAwesomeIcons.chartColumn,
      selectedIcon: FontAwesomeIcons.chartColumn,
      path: '/admin/reports',
    ),
    NavDestination(
      label: 'Exams',
      icon: FontAwesomeIcons.fileLines,
      selectedIcon: FontAwesomeIcons.fileLines,
      path: '/admin/exams',
    ),
    NavDestination(
      label: 'Transport',
      icon: FontAwesomeIcons.busSimple,
      selectedIcon: FontAwesomeIcons.busSimple,
      path: '/admin/transport',
    ),
    NavDestination(
      label: 'Library',
      icon: FontAwesomeIcons.bookOpen,
      selectedIcon: FontAwesomeIcons.bookOpen,
      path: '/admin/library',
    ),
    NavDestination(
      label: 'Hostel',
      icon: FontAwesomeIcons.bed,
      selectedIcon: FontAwesomeIcons.bed,
      path: '/admin/hostel',
    ),
    NavDestination(
      label: 'Staff',
      icon: FontAwesomeIcons.idBadge,
      selectedIcon: FontAwesomeIcons.idBadge,
      path: '/admin/staff',
    ),
    NavDestination(
      label: 'Timetable',
      icon: FontAwesomeIcons.calendarDays,
      selectedIcon: FontAwesomeIcons.calendarDays,
      path: '/admin/timetable',
    ),
    NavDestination(
      label: 'Homework',
      icon: FontAwesomeIcons.clipboardList,
      selectedIcon: FontAwesomeIcons.clipboardList,
      path: '/admin/homework',
    ),
    NavDestination(
      label: 'Events',
      icon: FontAwesomeIcons.calendarCheck,
      selectedIcon: FontAwesomeIcons.calendarCheck,
      path: '/admin/events',
    ),
    NavDestination(
      label: 'Analytics',
      icon: FontAwesomeIcons.chartLine,
      selectedIcon: FontAwesomeIcons.chartLine,
      path: '/admin/analytics',
    ),
    NavDestination(
      label: 'Admission',
      icon: FontAwesomeIcons.userPlus,
      selectedIcon: FontAwesomeIcons.userPlus,
      path: '/admin/admission',
    ),
    NavDestination(
      label: 'Certificates',
      icon: FontAwesomeIcons.certificate,
      selectedIcon: FontAwesomeIcons.certificate,
      path: '/admin/certificates',
    ),
    NavDestination(
      label: 'Parents',
      icon: FontAwesomeIcons.users,
      selectedIcon: FontAwesomeIcons.users,
      path: '/admin/parents',
    ),
    NavDestination(
      label: 'Inventory',
      icon: FontAwesomeIcons.boxesStacked,
      selectedIcon: FontAwesomeIcons.boxesStacked,
      path: '/admin/inventory',
    ),
    NavDestination(
      label: 'Settings',
      icon: FontAwesomeIcons.gear,
      selectedIcon: FontAwesomeIcons.gear,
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
