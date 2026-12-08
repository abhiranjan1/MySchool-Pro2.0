import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class ParentShell extends StatelessWidget {
  const ParentShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: FontAwesomeIcons.house,
      selectedIcon: FontAwesomeIcons.house,
      path: '/parent',
    ),
    NavDestination(
      label: 'Attendance',
      icon: FontAwesomeIcons.clipboardCheck,
      selectedIcon: FontAwesomeIcons.clipboardCheck,
      path: '/parent/attendance',
    ),
    NavDestination(
      label: 'Fees',
      icon: FontAwesomeIcons.moneyBillWave,
      selectedIcon: FontAwesomeIcons.moneyBillWave,
      path: '/parent/fees',
    ),
    NavDestination(
      label: 'Homework',
      icon: FontAwesomeIcons.clipboardList,
      selectedIcon: FontAwesomeIcons.clipboardList,
      path: '/parent/homework',
    ),
    NavDestination(
      label: 'Results',
      icon: FontAwesomeIcons.award,
      selectedIcon: FontAwesomeIcons.award,
      path: '/parent/results',
    ),
    NavDestination(
      label: 'Bus',
      icon: FontAwesomeIcons.busSimple,
      selectedIcon: FontAwesomeIcons.busSimple,
      path: '/parent/bus',
    ),
    NavDestination(
      label: 'Chat',
      icon: FontAwesomeIcons.commentDots,
      selectedIcon: FontAwesomeIcons.commentDots,
      path: '/parent/chat',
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
      headerSubtitle: 'Parent Portal',
      destinations: destinations,
      child: child,
    );
  }
}
