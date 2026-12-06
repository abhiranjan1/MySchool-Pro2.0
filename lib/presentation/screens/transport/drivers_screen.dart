import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class DriversScreen extends ConsumerWidget {
  const DriversScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busesAsync = ref.watch(busListProvider);

    return busesAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load drivers',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(busListProvider.notifier).refresh(),
      ),
      data: (buses) {
        if (buses.isEmpty) {
          return const EmptyState(
            icon: Icons.person_outline,
            title: 'No drivers on record',
          );
        }
        return RefreshIndicator(
          onRefresh: () => ref.read(busListProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: buses.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) => _DriverTile(bus: buses[index]),
          ),
        );
      },
    );
  }
}

class _DriverTile extends StatelessWidget {
  const _DriverTile({required this.bus});

  final BusEntity bus;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: AppColors.roleTransport.withValues(alpha: 0.12),
          child: Text(
            bus.driverName.isNotEmpty ? bus.driverName[0] : '?',
            style: const TextStyle(color: AppColors.roleTransport),
          ),
        ),
        title: Text(bus.driverName),
        subtitle: Text('${bus.number} · ${bus.routeName}'),
        trailing: IconButton(
          icon: const Icon(Icons.call, color: AppColors.success),
          tooltip: bus.driverPhone,
          onPressed: () => _callDriver(context, bus.driverPhone),
        ),
      ),
    );
  }

  Future<void> _callDriver(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not start a call to $phone')),
      );
    }
  }
}
