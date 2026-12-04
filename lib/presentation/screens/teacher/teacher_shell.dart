import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TeacherShell extends StatelessWidget {
  const TeacherShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      path: '/teacher',
    ),
    NavDestination(
      label: 'Attendance',
      icon: Icons.fact_check_outlined,
      selectedIcon: Icons.fact_check,
      path: '/teacher/attendance',
    ),
    NavDestination(
      label: 'Homework',
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
      path: '/teacher/homework',
    ),
    NavDestination(
      label: 'Marks',
      icon: Icons.grade_outlined,
      selectedIcon: Icons.grade,
      path: '/teacher/marks',
    ),
    NavDestination(
      label: 'Schedule',
      icon: Icons.schedule_outlined,
      selectedIcon: Icons.schedule,
      path: '/teacher/schedule',
    ),
    NavDestination(
      label: 'Chat',
      icon: Icons.chat_outlined,
      selectedIcon: Icons.chat,
      path: '/teacher/chat',
    ),
    NavDestination(
      label: 'Leave',
      icon: Icons.beach_access_outlined,
      selectedIcon: Icons.beach_access,
      path: '/teacher/leave',
    ),
    NavDestination(
      label: 'Materials',
      icon: Icons.folder_outlined,
      selectedIcon: Icons.folder,
      path: '/teacher/materials',
    ),
    NavDestination(
      label: 'Online Class',
      icon: Icons.videocam_outlined,
      selectedIcon: Icons.videocam,
      path: '/teacher/online-class',
    ),
    NavDestination(
      label: 'Reports',
      icon: Icons.assessment_outlined,
      selectedIcon: Icons.assessment,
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
