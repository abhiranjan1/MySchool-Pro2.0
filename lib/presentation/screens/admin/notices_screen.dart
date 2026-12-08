import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/notice_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  Future<void> _openNewNoticeDialog(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    NoticeType type = NoticeType.general;
    NoticePriority priority = NoticePriority.normal;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('New Notice'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: titleController,
                        decoration: const InputDecoration(labelText: 'Title'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: bodyController,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: 'Message'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<NoticeType>(
                        initialValue: type,
                        decoration: const InputDecoration(labelText: 'Type'),
                        items: NoticeType.values
                            .map(
                              (t) => DropdownMenuItem(
                                value: t,
                                child: Text(t.name.capitalize()),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setDialogState(() => type = v ?? type),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<NoticePriority>(
                        initialValue: priority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                        ),
                        items: NoticePriority.values
                            .map(
                              (p) => DropdownMenuItem(
                                value: p,
                                child: Text(p.name.capitalize()),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setDialogState(() => priority = v ?? priority),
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
                  child: const Text('Publish'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created != true || !context.mounted) return;
    final currentUser = ref.read(currentUserProvider);
    final notice = NoticeEntity(
      id: 'notice_${DateTime.now().microsecondsSinceEpoch}',
      schoolId: ref.read(currentSchoolIdProvider),
      title: titleController.text.trim(),
      body: bodyController.text.trim(),
      type: type,
      priority: priority,
      publishedBy: currentUser?.id ?? 'admin',
      publishedAt: DateTime.now(),
    );

    try {
      await ref.read(noticeListProvider.notifier).addNotice(notice);
      if (!context.mounted) return;
      context.showSuccessSnackBar('Notice published');
    } catch (e) {
      if (!context.mounted) return;
      context.showErrorSnackBar('Could not publish notice: $e');
    }
  }

  IconData _iconFor(NoticeType type) {
    switch (type) {
      case NoticeType.academic:
        return Icons.menu_book;
      case NoticeType.event:
        return Icons.event;
      case NoticeType.holiday:
        return Icons.celebration;
      case NoticeType.emergency:
        return Icons.warning_amber;
      case NoticeType.fee:
        return Icons.payments;
      case NoticeType.general:
        return Icons.campaign;
    }
  }

  Color _colorFor(NoticePriority priority) {
    switch (priority) {
      case NoticePriority.urgent:
        return AppColors.error;
      case NoticePriority.high:
        return AppColors.warning;
      case NoticePriority.normal:
      case NoticePriority.low:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesAsync = ref.watch(noticeListProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewNoticeDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New Notice'),
      ),
      body: noticesAsync.when(
        loading: () =>
            const ShimmerList(padding: EdgeInsets.fromLTRB(16, 16, 16, 88)),
        error: (error, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load notices',
          message: error.toString(),
          isError: true,
          actionLabel: 'Retry',
          onAction: () => ref.read(noticeListProvider.notifier).refresh(),
        ),
        data: (notices) {
          if (notices.isEmpty) {
            return const EmptyState(
              icon: Icons.campaign_outlined,
              title: 'No notices published yet',
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(noticeListProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: notices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final notice = notices[index];
                final color = _colorFor(notice.priority);
                return GlassCard(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(
                        _iconFor(notice.type),
                        color: color,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      notice.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      notice.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (notice.isPinned)
                          const Padding(
                            padding: EdgeInsets.only(right: 4),
                            child: Icon(Icons.push_pin, size: 16),
                          ),
                        PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'delete') {
                              await ref
                                  .read(noticeListProvider.notifier)
                                  .deleteNotice(notice.id);
                              if (context.mounted) {
                                context.showSuccessSnackBar('Notice deleted');
                              }
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
