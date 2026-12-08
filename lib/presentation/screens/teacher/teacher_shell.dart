import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class TeacherShell extends StatelessWidget {
  const TeacherShell({super.key, required this.child});

  final Widget child;

  static final destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: FontAwesomeIcons.house.data,
      selectedIcon: FontAwesomeIcons.house.data,
      path: '/teacher',
    ),
    NavDestination(
      label: 'Attendance',
      icon: FontAwesomeIcons.clipboardCheck.data,
      selectedIcon: FontAwesomeIcons.clipboardCheck.data,
      path: '/teacher/attendance',
    ),
    NavDestination(
      label: 'Homework',
      icon: FontAwesomeIcons.clipboardList.data,
      selectedIcon: FontAwesomeIcons.clipboardList.data,
      path: '/teacher/homework',
    ),
    NavDestination(
      label: 'Marks',
      icon: FontAwesomeIcons.star.data,
      selectedIcon: FontAwesomeIcons.star.data,
      path: '/teacher/marks',
    ),
    NavDestination(
      label: 'Schedule',
      icon: FontAwesomeIcons.calendarDays.data,
      selectedIcon: FontAwesomeIcons.calendarDays.data,
      path: '/teacher/schedule',
    ),
    NavDestination(
      label: 'Chat',
      icon: FontAwesomeIcons.commentDots.data,
      selectedIcon: FontAwesomeIcons.commentDots.data,
      path: '/teacher/chat',
    ),
    NavDestination(
      label: 'Leave',
      icon: FontAwesomeIcons.umbrellaBeach.data,
      selectedIcon: FontAwesomeIcons.umbrellaBeach.data,
      path: '/teacher/leave',
    ),
    NavDestination(
      label: 'Materials',
      icon: FontAwesomeIcons.folderOpen.data,
      selectedIcon: FontAwesomeIcons.folderOpen.data,
      path: '/teacher/materials',
    ),
    NavDestination(
      label: 'Online Class',
      icon: FontAwesomeIcons.video.data,
      selectedIcon: FontAwesomeIcons.video.data,
      path: '/teacher/online-class',
    ),
    NavDestination(
      label: 'Reports',
      icon: FontAwesomeIcons.chartColumn.data,
      selectedIcon: FontAwesomeIcons.chartColumn.data,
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
