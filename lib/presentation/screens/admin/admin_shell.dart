import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

/// Admin navigation shell with extended destinations.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  static final destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: FontAwesomeIcons.gaugeHigh.data,
      selectedIcon: FontAwesomeIcons.gaugeHigh.data,
      path: '/admin',
    ),
    NavDestination(
      label: 'Students',
      icon: FontAwesomeIcons.userGraduate.data,
      selectedIcon: FontAwesomeIcons.userGraduate.data,
      path: '/admin/students',
    ),
    NavDestination(
      label: 'Teachers',
      icon: FontAwesomeIcons.chalkboardUser.data,
      selectedIcon: FontAwesomeIcons.chalkboardUser.data,
      path: '/admin/teachers',
    ),
    NavDestination(
      label: 'Attendance',
      icon: FontAwesomeIcons.clipboardCheck.data,
      selectedIcon: FontAwesomeIcons.clipboardCheck.data,
      path: '/admin/attendance',
    ),
    NavDestination(
      label: 'Fees',
      icon: FontAwesomeIcons.moneyBillWave.data,
      selectedIcon: FontAwesomeIcons.moneyBillWave.data,
      path: '/admin/fees',
    ),
    NavDestination(
      label: 'Notices',
      icon: FontAwesomeIcons.bullhorn.data,
      selectedIcon: FontAwesomeIcons.bullhorn.data,
      path: '/admin/notices',
    ),
    NavDestination(
      label: 'Reports',
      icon: FontAwesomeIcons.chartColumn.data,
      selectedIcon: FontAwesomeIcons.chartColumn.data,
      path: '/admin/reports',
    ),
    NavDestination(
      label: 'Exams',
      icon: FontAwesomeIcons.fileLines.data,
      selectedIcon: FontAwesomeIcons.fileLines.data,
      path: '/admin/exams',
    ),
    NavDestination(
      label: 'Transport',
      icon: FontAwesomeIcons.busSimple.data,
      selectedIcon: FontAwesomeIcons.busSimple.data,
      path: '/admin/transport',
    ),
    NavDestination(
      label: 'Library',
      icon: FontAwesomeIcons.bookOpen.data,
      selectedIcon: FontAwesomeIcons.bookOpen.data,
      path: '/admin/library',
    ),
    NavDestination(
      label: 'Hostel',
      icon: FontAwesomeIcons.bed.data,
      selectedIcon: FontAwesomeIcons.bed.data,
      path: '/admin/hostel',
    ),
    NavDestination(
      label: 'Staff',
      icon: FontAwesomeIcons.idBadge.data,
      selectedIcon: FontAwesomeIcons.idBadge.data,
      path: '/admin/staff',
    ),
    NavDestination(
      label: 'Timetable',
      icon: FontAwesomeIcons.calendarDays.data,
      selectedIcon: FontAwesomeIcons.calendarDays.data,
      path: '/admin/timetable',
    ),
    NavDestination(
      label: 'Homework',
      icon: FontAwesomeIcons.clipboardList.data,
      selectedIcon: FontAwesomeIcons.clipboardList.data,
      path: '/admin/homework',
    ),
    NavDestination(
      label: 'Events',
      icon: FontAwesomeIcons.calendarCheck.data,
      selectedIcon: FontAwesomeIcons.calendarCheck.data,
      path: '/admin/events',
    ),
    NavDestination(
      label: 'Analytics',
      icon: FontAwesomeIcons.chartLine.data,
      selectedIcon: FontAwesomeIcons.chartLine.data,
      path: '/admin/analytics',
    ),
    NavDestination(
      label: 'Admission',
      icon: FontAwesomeIcons.userPlus.data,
      selectedIcon: FontAwesomeIcons.userPlus.data,
      path: '/admin/admission',
    ),
    NavDestination(
      label: 'Certificates',
      icon: FontAwesomeIcons.certificate.data,
      selectedIcon: FontAwesomeIcons.certificate.data,
      path: '/admin/certificates',
    ),
    NavDestination(
      label: 'Parents',
      icon: FontAwesomeIcons.users.data,
      selectedIcon: FontAwesomeIcons.users.data,
      path: '/admin/parents',
    ),
    NavDestination(
      label: 'Inventory',
      icon: FontAwesomeIcons.boxesStacked.data,
      selectedIcon: FontAwesomeIcons.boxesStacked.data,
      path: '/admin/inventory',
    ),
    NavDestination(
      label: 'Settings',
      icon: FontAwesomeIcons.gear.data,
      selectedIcon: FontAwesomeIcons.gear.data,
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
