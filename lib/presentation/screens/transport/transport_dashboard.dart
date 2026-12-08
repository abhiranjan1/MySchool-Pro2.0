import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class TransportDashboard extends ConsumerWidget {
  const TransportDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);

    // No Scaffold/AppBar here: RoleShellScaffold (TransportShell's parent)
    // already supplies the app bar, nav rail/drawer, and logout menu - an
    // inner Scaffold would just nest a second, redundant one.
    return busesAsync.when(
        loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
        error: (error, _) => EmptyState(
          icon: FontAwesomeIcons.circleExclamation.data,
          title: 'Could not load fleet data',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(busListProvider.notifier).refresh(),
        ),
        data: (buses) {
          final activeRoutes = buses.map((b) => b.routeName).toSet().length;
          final activeBuses = buses.where((b) => b.isActive).length;
          final inMaintenance =
              buses.where((b) => b.status == 'maintenance').length;
          final totalCapacity =
              buses.fold<int>(0, (sum, b) => sum + b.capacity);
          final totalOccupied =
              buses.fold<int>(0, (sum, b) => sum + b.occupiedSeats);

          return RefreshIndicator(
            onRefresh: () => ref.read(busListProvider.notifier).refresh(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  StatCard(
                    label: 'Active Routes',
                    value: '$activeRoutes',
                    icon: FontAwesomeIcons.route.data,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Buses',
                          value: '${buses.length}',
                          icon: FontAwesomeIcons.busSimple.data,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Active',
                          value: '$activeBuses',
                          icon: FontAwesomeIcons.locationCrosshairs.data,
                          iconColor: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'In Maintenance',
                          value: '$inMaintenance',
                          icon: FontAwesomeIcons.wrench.data,
                          iconColor: AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Seats Filled',
                          value: '$totalOccupied/$totalCapacity',
                          icon: FontAwesomeIcons.chair.data,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  GlassCard(
                    onTap: () => context.go('/transport/gps'),
                    child: const ListTile(
                      leading: Icon(FontAwesomeIcons.mapLocationDot.data, color: AppColors.roleTransport),
                      title: Text('Live fleet map'),
                      subtitle: Text('Track all buses in real-time'),
                      trailing: Icon(FontAwesomeIcons.chevronRight.data),
                    ),
                  ),
                  if (buses.isEmpty) ...[
                    const SizedBox(height: 24),
                    const EmptyState(
                      icon: FontAwesomeIcons.busSimple.data,
                      title: 'No buses registered',
                      message: 'Add a vehicle to the fleet to get started.',
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
  }
}
