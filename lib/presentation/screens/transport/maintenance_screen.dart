import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/domain/entities/maintenance_record_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MaintenanceScreen extends ConsumerWidget {
  const MaintenanceScreen({super.key});

  Future<void> _openAddRecordDialog(BuildContext context, WidgetRef ref) async {
    final buses = ref.read(busListProvider).valueOrNull ?? const <BusEntity>[];
    if (buses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No vehicles registered yet')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final serviceTypeController = TextEditingController();
    final costController = TextEditingController();
    final descriptionController = TextEditingController();
    final servicedByController = TextEditingController();
    BusEntity selectedBus = buses.first;
    DateTime nextServiceDue = DateTime.now().add(const Duration(days: 90));

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Add Service Record'),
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
                        controller: serviceTypeController,
                        decoration: const InputDecoration(
                          labelText: 'Service type',
                          hintText: 'Oil change, brake check...',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: costController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Cost (₹)'),
                        validator: (v) =>
                            double.tryParse(v ?? '') == null ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: servicedByController,
                        decoration: const InputDecoration(
                          labelText: 'Serviced by',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Next due: ${nextServiceDue.day}/${nextServiceDue.month}/${nextServiceDue.year}',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: dialogContext,
                                initialDate: nextServiceDue,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 730),
                                ),
                              );
                              if (picked != null) {
                                setDialogState(() => nextServiceDue = picked);
                              }
                            },
                            icon: const Icon(Icons.date_range, size: 16),
                            label: const Text('Pick date'),
                          ),
                        ],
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
    final record = MaintenanceRecordEntity(
      id: 'maint_${DateTime.now().microsecondsSinceEpoch}',
      schoolId: ref.read(currentSchoolIdProvider),
      busId: selectedBus.id,
      busNumber: selectedBus.number,
      serviceDate: DateTime.now(),
      serviceType: serviceTypeController.text.trim(),
      cost: double.parse(costController.text),
      servicedBy: servicedByController.text.trim().isEmpty
          ? (currentUser?.displayName ?? 'Transport Staff')
          : servicedByController.text.trim(),
      description: descriptionController.text.trim().nullIfEmpty,
      nextServiceDue: nextServiceDue,
    );

    try {
      await ref.read(maintenanceRecordListProvider.notifier).addRecord(record);
      if (!context.mounted) return;
      context.showSuccessSnackBar('Service record saved for ${selectedBus.number}');
    } catch (e) {
      if (!context.mounted) return;
      context.showErrorSnackBar('Could not save record: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(maintenanceRecordListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddRecordDialog(context, ref),
        icon: const Icon(Icons.build),
        label: const Text('Add Record'),
      ),
      body: recordsAsync.when(
        loading: () => const ShimmerList(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 88),
        ),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load maintenance records',
          message: '$error',
          isError: true,
          actionLabel: 'Retry',
          onAction: () =>
              ref.read(maintenanceRecordListProvider.notifier).refresh(),
        ),
        data: (records) {
          if (records.isEmpty) {
            return const EmptyState(
              icon: Icons.build_outlined,
              title: 'No service records yet',
              message: 'Add a record to start tracking vehicle maintenance.',
            );
          }

          final dueSoonCount = records.where((r) => r.isDueSoon).length;
          final totalSpend = records.fold<double>(0, (sum, r) => sum + r.cost);

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(maintenanceRecordListProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Due Soon',
                        value: '$dueSoonCount',
                        icon: Icons.warning_amber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        label: 'Total Spend',
                        value: '₹${totalSpend.toStringAsFixed(0)}',
                        icon: Icons.payments,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...records.map(
                  (record) => GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            (record.isDueSoon
                                    ? AppColors.warning
                                    : AppColors.roleTransport)
                                .withValues(alpha: 0.12),
                        child: Icon(
                          Icons.build,
                          color: record.isDueSoon
                              ? AppColors.warning
                              : AppColors.roleTransport,
                        ),
                      ),
                      title: Text(
                        '${record.busNumber} · ${record.serviceType}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${record.serviceDate.day}/${record.serviceDate.month}/${record.serviceDate.year}'
                        ' · ${record.servicedBy}'
                        '${record.nextServiceDue != null ? ' · Next due ${record.nextServiceDue!.day}/${record.nextServiceDue!.month}/${record.nextServiceDue!.year}' : ''}',
                      ),
                      trailing: Text(
                        '₹${record.cost.toStringAsFixed(0)}',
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
