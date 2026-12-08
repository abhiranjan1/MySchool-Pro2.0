import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/domain/entities/fuel_log_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FuelScreen extends ConsumerWidget {
  const FuelScreen({super.key});

  Future<void> _openAddFuelLogDialog(BuildContext context, WidgetRef ref) async {
    final buses = ref.read(busListProvider).valueOrNull ?? const <BusEntity>[];
    if (buses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No vehicles registered yet')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final litersController = TextEditingController();
    final costController = TextEditingController();
    final odometerController = TextEditingController();
    BusEntity selectedBus = buses.first;

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Log Fuel Fill-up'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<BusEntity>(
                        initialValue: selectedBus,
                        decoration: const InputDecoration(labelText: 'Vehicle'),
                        items: buses
                            .map(
                              (b) => DropdownMenuItem(
                                value: b,
                                child: Text('${b.number} · ${b.routeName}'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setDialogState(
                          () => selectedBus = v ?? selectedBus,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: litersController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Liters filled',
                        ),
                        validator: (v) =>
                            double.tryParse(v ?? '') == null ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: costController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Cost per liter (₹)',
                        ),
                        validator: (v) =>
                            double.tryParse(v ?? '') == null ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: odometerController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Odometer reading (km)',
                        ),
                        validator: (v) =>
                            int.tryParse(v ?? '') == null ? 'Required' : null,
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
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (added != true || !context.mounted) return;
    final currentUser = ref.read(currentUserProvider);
    final log = FuelLogEntity(
      id: 'fuel_${DateTime.now().microsecondsSinceEpoch}',
      schoolId: ref.read(currentSchoolIdProvider),
      busId: selectedBus.id,
      busNumber: selectedBus.number,
      date: DateTime.now(),
      liters: double.parse(litersController.text),
      costPerLiter: double.parse(costController.text),
      odometerReading: int.parse(odometerController.text),
      filledBy: currentUser?.displayName ?? 'Transport Staff',
    );

    try {
      await ref.read(fuelLogListProvider.notifier).addLog(log);
      if (!context.mounted) return;
      context.showSuccessSnackBar('Fuel log saved for ${selectedBus.number}');
    } catch (e) {
      if (!context.mounted) return;
      context.showErrorSnackBar('Could not save fuel log: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(fuelLogListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddFuelLogDialog(context, ref),
        icon: const Icon(Icons.local_gas_station),
        label: const Text('Log Fill-up'),
      ),
      body: logsAsync.when(
        loading: () => const ShimmerList(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 88),
        ),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load fuel logs',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(fuelLogListProvider.notifier).refresh(),
        ),
        data: (logs) {
          if (logs.isEmpty) {
            return const EmptyState(
              icon: Icons.local_gas_station_outlined,
              title: 'No fuel logs yet',
              message: 'Log a fill-up to start tracking fuel costs.',
            );
          }

          final totalLiters = logs.fold<double>(0, (sum, l) => sum + l.liters);
          final totalCost = logs.fold<double>(0, (sum, l) => sum + l.totalCost);

          return RefreshIndicator(
            onRefresh: () => ref.read(fuelLogListProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Total Liters',
                        value: totalLiters.toStringAsFixed(1),
                        icon: Icons.local_gas_station,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Total Spend',
                        value: '₹${totalCost.toStringAsFixed(0)}',
                        icon: Icons.payments,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...logs.map(
                  (log) => GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.roleTransport.withValues(
                          alpha: 0.12,
                        ),
                        child: const Icon(
                          Icons.local_gas_station,
                          color: AppColors.roleTransport,
                        ),
                      ),
                      title: Text(
                        '${log.busNumber} · ${log.liters.toStringAsFixed(1)} L',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${log.date.day}/${log.date.month}/${log.date.year} · '
                        '${log.odometerReading} km · by ${log.filledBy}',
                      ),
                      trailing: Text(
                        '₹${log.totalCost.toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
