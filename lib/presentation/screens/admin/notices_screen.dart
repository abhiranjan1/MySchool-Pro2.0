import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';
import 'package:edu_connect/presentation/providers/notice_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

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
        onPressed: () {
          context.showSnackBar('New Notice form coming soon');
        },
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
                    trailing: notice.isPinned
                        ? const Icon(Icons.push_pin, size: 16)
                        : const Icon(Icons.chevron_right),
                    onTap: () {},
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
