import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransportAdminScreen extends ConsumerWidget {
  const TransportAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);
    final buses = busesAsync.valueOrNull ?? const <BusEntity>[];
    final totalStudents = buses.fold<int>(0, (sum, b) => sum + b.occupiedSeats);

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Buses',
                    value: '${buses.length}',
                    icon: Icons.route,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Students',
                    value: '$totalStudents',
                    icon: Icons.people,
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            labelColor: AppColors.primary,
            tabs: const [
              Tab(text: 'Buses'),
              Tab(text: 'Routes'),
              Tab(text: 'Drivers'),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [_BusesTab(), _RoutesTab(), _DriversTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class _BusesTab extends ConsumerWidget {
  const _BusesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);
    return busesAsync.when(
      loading: () => const ShimmerList(itemCount: 4),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load buses',
        message: '$err',
      ),
      data: (buses) {
        if (buses.isEmpty) {
          return const EmptyState(
            icon: Icons.directions_bus,
            title: 'No buses yet',
            message: 'Add buses to the fleet to see them here.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(busListProvider.notifier).refresh(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: buses.length,
            itemBuilder: (_, i) {
              final b = buses[i];
              final active = b.status == 'active';
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: const Icon(
                      Icons.directions_bus,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    b.number,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${b.occupiedSeats}/${b.capacity} seats filled',
                  ),
                  trailing: Chip(
                    label: Text(
                      active ? 'Active' : 'Maintenance',
                      style: const TextStyle(fontSize: 11),
                    ),
                    backgroundColor: active
                        ? AppColors.success.withValues(alpha: 0.12)
                        : AppColors.warning.withValues(alpha: 0.12),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _RoutesTab extends ConsumerWidget {
  const _RoutesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);
    return busesAsync.when(
      loading: () => const ShimmerList(itemCount: 4),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load routes',
        message: '$err',
      ),
      data: (buses) {
        if (buses.isEmpty) {
          return const EmptyState(
            icon: Icons.route,
            title: 'No routes yet',
            message: 'Routes are derived from buses in the fleet.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: buses.length,
          itemBuilder: (_, i) {
            final b = buses[i];
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.route, color: AppColors.primary),
                title: Text(
                  b.routeName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('Bus ${b.number}'),
                trailing: Text(
                  '${b.occupiedSeats} students',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DriversTab extends ConsumerWidget {
  const _DriversTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);
    return busesAsync.when(
      loading: () => const ShimmerList(itemCount: 4),
      error: (err, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load drivers',
        message: '$err',
      ),
      data: (buses) {
        if (buses.isEmpty) {
          return const EmptyState(
            icon: Icons.person,
            title: 'No drivers yet',
            message: 'Drivers are derived from buses in the fleet.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: buses.length,
          itemBuilder: (_, i) {
            final b = buses[i];
            return GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                  child: Text(
                    b.driverName.isNotEmpty ? b.driverName[0] : '?',
                    style: const TextStyle(color: AppColors.secondary),
                  ),
                ),
                title: Text(b.driverName),
                subtitle: Text(b.driverPhone),
                trailing: Chip(
                  label: Text(
                    b.routeName,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
