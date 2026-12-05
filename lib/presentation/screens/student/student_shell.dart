import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StudentShell extends StatelessWidget {
  const StudentShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      path: '/student',
    ),
    NavDestination(
      label: 'Attendance',
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
      path: '/student/attendance',
    ),
    NavDestination(
      label: 'Homework',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
      path: '/student/homework',
    ),
    NavDestination(
      label: 'Fees',
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments,
      path: '/student/fees',
    ),
    NavDestination(
      label: 'Results',
      icon: Icons.emoji_events_outlined,
      selectedIcon: Icons.emoji_events,
      path: '/student/results',
    ),
    NavDestination(
      label: 'Timetable',
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      path: '/student/timetable',
    ),
    NavDestination(
      label: 'Notices',
      icon: Icons.campaign_outlined,
      selectedIcon: Icons.campaign,
      path: '/student/notices',
    ),
    NavDestination(
      label: 'Chat',
      icon: Icons.chat_outlined,
      selectedIcon: Icons.chat,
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
