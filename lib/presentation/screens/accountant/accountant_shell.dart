import 'package:edu_connect/core/widgets/role_shell_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class AccountantShell extends StatelessWidget {
  const AccountantShell({super.key, required this.child});

  final Widget child;

  static const destinations = <NavDestination>[
    NavDestination(
      label: 'Dashboard',
      icon: FontAwesomeIcons.gaugeHigh.data,
      selectedIcon: FontAwesomeIcons.gaugeHigh.data,
      path: '/accountant',
    ),
    NavDestination(
      label: 'Collection',
      icon: FontAwesomeIcons.moneyBillWave.data,
      selectedIcon: FontAwesomeIcons.moneyBillWave.data,
      path: '/accountant/collection',
    ),
    NavDestination(
      label: 'Expenses',
      icon: FontAwesomeIcons.wallet.data,
      selectedIcon: FontAwesomeIcons.wallet.data,
      path: '/accountant/expenses',
    ),
    NavDestination(
      label: 'Income',
      icon: FontAwesomeIcons.arrowTrendUp.data,
      selectedIcon: FontAwesomeIcons.arrowTrendUp.data,
      path: '/accountant/income',
    ),
    NavDestination(
      label: 'Invoices',
      icon: FontAwesomeIcons.fileInvoice.data,
      selectedIcon: FontAwesomeIcons.fileInvoice.data,
      path: '/accountant/invoices',
    ),
    NavDestination(
      label: 'Payroll',
      icon: FontAwesomeIcons.moneyCheckDollar.data,
      selectedIcon: FontAwesomeIcons.moneyCheckDollar.data,
      path: '/accountant/payroll',
    ),
    NavDestination(
      label: 'GST',
      icon: FontAwesomeIcons.buildingColumns.data,
      selectedIcon: FontAwesomeIcons.buildingColumns.data,
      path: '/accountant/gst',
    ),
    NavDestination(
      label: 'Export',
      icon: FontAwesomeIcons.fileArrowDown.data,
      selectedIcon: FontAwesomeIcons.fileArrowDown.data,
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
