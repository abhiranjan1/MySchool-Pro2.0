import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VehiclesScreen extends ConsumerStatefulWidget {
  const VehiclesScreen({super.key});

  @override
  ConsumerState<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends ConsumerState<VehiclesScreen> {
  Future<void> _openAddBusDialog() async {
    final formKey = GlobalKey<FormState>();
    final numberController = TextEditingController();
    final routeController = TextEditingController();
    final driverNameController = TextEditingController();
    final driverPhoneController = TextEditingController();
    final capacityController = TextEditingController(text: '40');
    String status = 'active';
    const statuses = ['active', 'maintenance', 'inactive'];

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Add Bus'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: numberController,
                        decoration: const InputDecoration(
                          labelText: 'Bus number',
                          hintText: 'MH-12-AB-1234',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: routeController,
                        decoration: const InputDecoration(
                          labelText: 'Route name',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: driverNameController,
                        decoration: const InputDecoration(
                          labelText: 'Driver name',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: driverPhoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Driver phone',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: capacityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Seat capacity',
                        ),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          return (n == null || n <= 0)
                              ? 'Enter a valid number'
                              : null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                        ),
                        items: statuses
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s.capitalize()),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setDialogState(() => status = v ?? status),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created != true || !mounted) return;
    final now = DateTime.now();
    final bus = BusEntity(
      id: 'bus_${now.microsecondsSinceEpoch}',
      schoolId: ref.read(currentSchoolIdProvider),
      number: numberController.text.trim(),
      routeName: routeController.text.trim(),
      driverName: driverNameController.text.trim(),
      driverPhone: driverPhoneController.text.trim(),
      capacity: int.tryParse(capacityController.text.trim()) ?? 40,
      occupiedSeats: 0,
      status: status,
    );

    try {
      await ref.read(busListProvider.notifier).addBus(bus);
      if (!mounted) return;
      context.showSuccessSnackBar('Bus ${bus.number} added');
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Could not add bus: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final busesAsync = ref.watch(busListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddBusDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Bus'),
      ),
      body: busesAsync.when(
        loading: () =>
            const ShimmerList(padding: EdgeInsets.fromLTRB(16, 16, 16, 88)),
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
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: buses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final bus = buses[index];
                return _VehicleTile(
                  bus: bus,
                  onDelete: () async {
                    await ref.read(busListProvider.notifier).deleteBus(bus.id);
                    if (context.mounted) {
                      context.showSuccessSnackBar('Bus ${bus.number} removed');
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _VehicleTile extends StatelessWidget {
  const _VehicleTile({required this.bus, required this.onDelete});

  final BusEntity bus;
  final VoidCallback onDelete;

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
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'delete', child: Text('Remove')),
            ],
          ),
        ],
      ),
    );
  }
}
