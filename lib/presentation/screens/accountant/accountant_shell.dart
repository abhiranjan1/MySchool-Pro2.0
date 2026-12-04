import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AccountantShell extends StatelessWidget {
  const AccountantShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      path: '/accountant',
    ),
    NavDestination(
      label: 'Collection',
      icon: Icons.payments_outlined,
      selectedIcon: Icons.payments,
      path: '/accountant/collection',
    ),
    NavDestination(
      label: 'Expenses',
      icon: Icons.money_off_outlined,
      selectedIcon: Icons.money_off,
      path: '/accountant/expenses',
    ),
    NavDestination(
      label: 'Income',
      icon: Icons.trending_up_outlined,
      selectedIcon: Icons.trending_up,
      path: '/accountant/income',
    ),
    NavDestination(
      label: 'Invoices',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long,
      path: '/accountant/invoices',
    ),
    NavDestination(
      label: 'Payroll',
      icon: Icons.people_outlined,
      selectedIcon: Icons.people,
      path: '/accountant/payroll',
    ),
    NavDestination(
      label: 'GST',
      icon: Icons.account_balance_outlined,
      selectedIcon: Icons.account_balance,
      path: '/accountant/gst',
    ),
    NavDestination(
      label: 'Export',
      icon: Icons.file_download_outlined,
      selectedIcon: Icons.file_download,
      path: '/accountant/export',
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
      headerSubtitle: 'Finance Portal',
      destinations: destinations,
      child: child,
    );
  }
}
