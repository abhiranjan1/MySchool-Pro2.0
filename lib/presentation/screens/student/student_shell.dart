import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class StudentShell extends StatelessWidget {
  const StudentShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: FontAwesomeIcons.house.data,
      selectedIcon: FontAwesomeIcons.house.data,
      path: '/student',
    ),
    NavDestination(
      label: 'Attendance',
      icon: FontAwesomeIcons.clipboardCheck.data,
      selectedIcon: FontAwesomeIcons.clipboardCheck.data,
      path: '/student/attendance',
    ),
    NavDestination(
      label: 'Homework',
      icon: FontAwesomeIcons.clipboardList.data,
      selectedIcon: FontAwesomeIcons.clipboardList.data,
      path: '/student/homework',
    ),
    NavDestination(
      label: 'Fees',
      icon: FontAwesomeIcons.moneyBillWave.data,
      selectedIcon: FontAwesomeIcons.moneyBillWave.data,
      path: '/student/fees',
    ),
    NavDestination(
      label: 'Results',
      icon: FontAwesomeIcons.award.data,
      selectedIcon: FontAwesomeIcons.award.data,
      path: '/student/results',
    ),
    NavDestination(
      label: 'Timetable',
      icon: FontAwesomeIcons.calendarDays.data,
      selectedIcon: FontAwesomeIcons.calendarDays.data,
      path: '/student/timetable',
    ),
    NavDestination(
      label: 'Notices',
      icon: FontAwesomeIcons.bullhorn.data,
      selectedIcon: FontAwesomeIcons.bullhorn.data,
      path: '/student/notices',
    ),
    NavDestination(
      label: 'Chat',
      icon: FontAwesomeIcons.commentDots.data,
      selectedIcon: FontAwesomeIcons.commentDots.data,
      path: '/student/chat',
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
      headerSubtitle: 'Student Portal',
      destinations: destinations,
      child: child,
    );
  }
}
