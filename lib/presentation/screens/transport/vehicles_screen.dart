import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VehiclesScreen extends ConsumerWidget {
  const VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);

    return busesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load vehicles',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(busListProvider.notifier).refresh(),
      ),
      data: (buses) {
        if (buses.isEmpty) {
          return const EmptyState(
            icon: Icons.directions_bus_outlined,
            title: 'No vehicles registered',
            message: 'Add a bus to the fleet to see it here.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(busListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: buses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _VehicleTile(bus: buses[index]),
          ),
        );
      },
    );
  }
}

class _VehicleTile extends StatelessWidget {
  const _VehicleTile({required this.bus});

  final BusEntity bus;

  Color get _statusColor => switch (bus.status) {
        'active' => AppColors.success,
        'maintenance' => AppColors.warning,
        _ => AppColors.error,
      };

  String get _statusLabel => switch (bus.status) {
        'active' => 'Active',
        'maintenance' => 'Maintenance',
        _ => 'Inactive',
      };

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.roleTransport.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.directions_bus,
              color: AppColors.roleTransport,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bus.number,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(bus.routeName),
                const SizedBox(height: 2),
                Text(
                  '${bus.occupiedSeats}/${bus.capacity} seats',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Chip(
            label: Text(_statusLabel, style: const TextStyle(fontSize: 11)),
            backgroundColor: _statusColor.withValues(alpha: 0.15),
            labelStyle: TextStyle(color: _statusColor),
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
