import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransportDashboard extends ConsumerWidget {
  const TransportDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transport'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const StatCard(
              label: 'Active Routes',
              value: '12',
              icon: Icons.route,
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Buses',
                    value: '18',
                    icon: Icons.directions_bus,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'On Trip',
                    value: '9',
                    icon: Icons.gps_fixed,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            GlassCard(
              child: ListTile(
                leading: Icon(Icons.map, color: AppColors.roleTransport),
                title: const Text('Live fleet map'),
                subtitle: const Text('Track all buses in real-time'),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
