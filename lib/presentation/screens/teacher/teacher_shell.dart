import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class TeacherShell extends StatelessWidget {
  const TeacherShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: FontAwesomeIcons.house,
      selectedIcon: FontAwesomeIcons.house,
      path: '/teacher',
    ),
    NavDestination(
      label: 'Attendance',
      icon: FontAwesomeIcons.clipboardCheck,
      selectedIcon: FontAwesomeIcons.clipboardCheck,
      path: '/teacher/attendance',
    ),
    NavDestination(
      label: 'Homework',
      icon: FontAwesomeIcons.clipboardList,
      selectedIcon: FontAwesomeIcons.clipboardList,
      path: '/teacher/homework',
    ),
    NavDestination(
      label: 'Marks',
      icon: FontAwesomeIcons.star,
      selectedIcon: FontAwesomeIcons.star,
      path: '/teacher/marks',
    ),
    NavDestination(
      label: 'Schedule',
      icon: FontAwesomeIcons.calendarDays,
      selectedIcon: FontAwesomeIcons.calendarDays,
      path: '/teacher/schedule',
    ),
    NavDestination(
      label: 'Chat',
      icon: FontAwesomeIcons.commentDots,
      selectedIcon: FontAwesomeIcons.commentDots,
      path: '/teacher/chat',
    ),
    NavDestination(
      label: 'Leave',
      icon: FontAwesomeIcons.umbrellaBeach,
      selectedIcon: FontAwesomeIcons.umbrellaBeach,
      path: '/teacher/leave',
    ),
    NavDestination(
      label: 'Materials',
      icon: FontAwesomeIcons.folderOpen,
      selectedIcon: FontAwesomeIcons.folderOpen,
      path: '/teacher/materials',
    ),
    NavDestination(
      label: 'Online Class',
      icon: FontAwesomeIcons.video,
      selectedIcon: FontAwesomeIcons.video,
      path: '/teacher/online-class',
    ),
    NavDestination(
      label: 'Reports',
      icon: FontAwesomeIcons.chartColumn,
      selectedIcon: FontAwesomeIcons.chartColumn,
      path: '/teacher/reports',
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
      headerSubtitle: 'Teacher Portal',
      destinations: destinations,
      child: child,
    );
  }
}
