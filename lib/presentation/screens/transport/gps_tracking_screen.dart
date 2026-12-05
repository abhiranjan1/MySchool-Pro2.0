import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/presentation/providers/bus_tracking_provider.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Live (simulated) positions for every active bus in the fleet. See
/// [BusLocationEntity] for why this shows stop-progress rather than a real
/// map — there's no fleet GPS hardware behind this app yet.
class GpsTrackingScreen extends ConsumerWidget {
  const GpsTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);

    return busesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load fleet',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(busListProvider.notifier).refresh(),
      ),
      data: (buses) {
        final active = buses.where((b) => b.isActive).toList();
        if (active.isEmpty) {
          return const EmptyState(
            icon: Icons.gps_off_outlined,
            title: 'No buses currently on the road',
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(busListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: active.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _LiveBusTile(bus: active[index]),
          ),
        );
      },
    );
  }
}

class _LiveBusTile extends ConsumerWidget {
  const _LiveBusTile({required this.bus});

  final BusEntity bus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationAsync = ref.watch(busLocationProvider(bus.id));

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_bus, color: AppColors.roleTransport),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${bus.number} · ${bus.routeName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          locationAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text('Could not load location: $error'),
            data: (location) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.hasArrived
                        ? 'Arrived at final stop'
                        : 'Currently near: ${location.currentStopName}',
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: location.progressToNextStop.clamp(0, 1),
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 8),
                  if (location.nextStopName != null)
                    Text(
                      'Next stop: ${location.nextStopName} · '
                      'ETA ${location.etaMinutesToNextStop} min',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
