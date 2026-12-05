import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RoutesScreen extends ConsumerWidget {
  const RoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);

    return busesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load routes',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(busListProvider.notifier).refresh(),
      ),
      data: (buses) {
        if (buses.isEmpty) {
          return const EmptyState(
            icon: Icons.route_outlined,
            title: 'No routes configured',
          );
        }

        final byRoute = <String, List<BusEntity>>{};
        for (final bus in buses) {
          byRoute.putIfAbsent(bus.routeName, () => []).add(bus);
        }
        final routeNames = byRoute.keys.toList()..sort();

        return RefreshIndicator(
          onRefresh: () => ref.read(busListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: routeNames.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final name = routeNames[index];
              return _RouteCard(routeName: name, buses: byRoute[name]!);
            },
          ),
        );
      },
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.routeName, required this.buses});

  final String routeName;
  final List<BusEntity> buses;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route, color: AppColors.roleTransport),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  routeName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          ...buses.map(
            (bus) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(child: Text('${bus.number} · ${bus.driverName}')),
                  Text('${bus.occupiedSeats}/${bus.capacity}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
