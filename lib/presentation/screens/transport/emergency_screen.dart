import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/domain/entities/bus_entity.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/notice_provider.dart';
import 'package:edu_connect/presentation/providers/transport_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Emergency contacts and a real emergency-broadcast action for the
/// transport team. "Send Emergency Alert" publishes an actual urgent
/// [NoticeEntity] through [noticeListProvider] — the same notice feed the
/// Admin "Notices" screen and every role's shell both already read from —
/// rather than only showing a toast.
class EmergencyScreen extends ConsumerWidget {
  const EmergencyScreen({super.key});

  static const _contacts = [
    (name: 'Police Control Room', number: '100', icon: Icons.local_police),
    (name: 'Ambulance', number: '108', icon: Icons.local_hospital),
    (name: 'Fire Department', number: '101', icon: Icons.local_fire_department),
    (
      name: 'Transport In-Charge (School)',
      number: '+91-9876500000',
      icon: Icons.support_agent,
    ),
  ];

  Future<void> _sendAlert(BuildContext context, WidgetRef ref) async {
    final buses = ref.read(busListProvider).valueOrNull ?? const <BusEntity>[];
    BusEntity? selectedBus;
    final descriptionController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Send Emergency Alert'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'This publishes an urgent notice visible to the '
                      'whole school, including Admin and parents.',
                      style: TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    if (buses.isNotEmpty)
                      DropdownButtonFormField<BusEntity?>(
                        initialValue: selectedBus,
                        decoration: const InputDecoration(
                          labelText: 'Affected vehicle (optional)',
                        ),
                        items: [
                          const DropdownMenuItem<BusEntity?>(
                            value: null,
                            child: Text('Not vehicle-specific'),
                          ),
                          ...buses.map(
                            (b) => DropdownMenuItem<BusEntity?>(
                              value: b,
                              child: Text('${b.number} · ${b.routeName}'),
                            ),
                          ),
                        ],
                        onChanged: (v) => setDialogState(() => selectedBus = v),
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'What happened?',
                        hintText: 'Describe the emergency',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.error,
                  ),
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.of(dialogContext).pop(true);
                    }
                  },
                  child: const Text('Send Alert'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    final currentUser = ref.read(currentUserProvider);
    final vehiclePart = selectedBus != null
        ? ' (Vehicle ${selectedBus!.number} · ${selectedBus!.routeName})'
        : '';
    final notice = NoticeEntity(
      id: 'notice_${DateTime.now().microsecondsSinceEpoch}',
      schoolId: ref.read(currentSchoolIdProvider),
      title: 'Transport Emergency Alert$vehiclePart',
      body: descriptionController.text.trim(),
      type: NoticeType.emergency,
      priority: NoticePriority.urgent,
      publishedBy: currentUser?.id ?? 'transport',
      publishedAt: DateTime.now(),
      isPinned: true,
    );

    try {
      await ref.read(noticeListProvider.notifier).addNotice(notice);
      if (!context.mounted) return;
      context.showSuccessSnackBar('Emergency alert published to the school');
    } catch (e) {
      if (!context.mounted) return;
      context.showErrorSnackBar('Could not send alert: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          onTap: () => _sendAlert(context, ref),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.emergency, color: AppColors.error),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Send Emergency Alert',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Text(
                      'Publishes an urgent notice to the whole school',
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.error),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Emergency Contacts',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ..._contacts.map(
          (contact) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Icon(contact.icon, color: AppColors.primary),
              ),
              title: Text(contact.name),
              subtitle: Text(contact.number),
              trailing: IconButton(
                icon: const Icon(Icons.copy, size: 18),
                tooltip: 'Copy number',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: contact.number));
                  context.showSuccessSnackBar('${contact.name} number copied');
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
