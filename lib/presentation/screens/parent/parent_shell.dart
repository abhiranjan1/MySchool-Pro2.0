import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class ParentShell extends StatelessWidget {
  const ParentShell({super.key, required this.child});

  final Widget child;

  static final destinations = <NavDestination>[
    NavDestination(
      label: 'Home',
      icon: FontAwesomeIcons.house.data,
      selectedIcon: FontAwesomeIcons.house.data,
      path: '/parent',
    ),
    NavDestination(
      label: 'Attendance',
      icon: FontAwesomeIcons.clipboardCheck.data,
      selectedIcon: FontAwesomeIcons.clipboardCheck.data,
      path: '/parent/attendance',
    ),
    NavDestination(
      label: 'Fees',
      icon: FontAwesomeIcons.moneyBillWave.data,
      selectedIcon: FontAwesomeIcons.moneyBillWave.data,
      path: '/parent/fees',
    ),
    NavDestination(
      label: 'Homework',
      icon: FontAwesomeIcons.clipboardList.data,
      selectedIcon: FontAwesomeIcons.clipboardList.data,
      path: '/parent/homework',
    ),
    NavDestination(
      label: 'Results',
      icon: FontAwesomeIcons.award.data,
      selectedIcon: FontAwesomeIcons.award.data,
      path: '/parent/results',
    ),
    NavDestination(
      label: 'Bus',
      icon: FontAwesomeIcons.busSimple.data,
      selectedIcon: FontAwesomeIcons.busSimple.data,
      path: '/parent/bus',
    ),
    NavDestination(
      label: 'Chat',
      icon: FontAwesomeIcons.commentDots.data,
      selectedIcon: FontAwesomeIcons.commentDots.data,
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
