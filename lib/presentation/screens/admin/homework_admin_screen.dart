import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/presentation/providers/homework_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class HomeworkAdminScreen extends ConsumerWidget {
  const HomeworkAdminScreen({super.key});

  /// Formats a mock id like `subject_math` into `Math`.
  String _prettifySubject(String id) {
    final parts = id.split('_');
    final label = parts.length > 1 ? parts.sublist(1).join(' ') : id;
    return label.capitalizeWords();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeworkAsync = ref.watch(homeworkListProvider);

    return homeworkAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load homework',
        message: error.toString(),
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(homeworkListProvider.notifier).refresh(),
      ),
      data: (homeworkList) {
        final active = homeworkList
            .where((h) => h.status == HomeworkStatus.active)
            .length;
        final overdue = homeworkList.where((h) => h.isOverdue).length;

        return RefreshIndicator(
          onRefresh: () => ref.read(homeworkListProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Assigned',
                      value: '${homeworkList.length}',
                      icon: Icons.assignment,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Active',
                      value: '$active',
                      icon: Icons.pending_actions,
                      trend: overdue > 0 ? '$overdue overdue' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (homeworkList.isEmpty)
                const EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'No homework assigned yet',
                )
              else
                ...homeworkList.map((homework) {
                  final overdueNow = homework.isOverdue;
                  return GlassCard(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                homework.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Chip(
                              label: Text(
                                _prettifySubject(homework.subjectId),
                                style: const TextStyle(fontSize: 11),
                              ),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Due ${DateFormat('dd MMM yyyy').format(homework.dueDate)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              overdueNow
                                  ? Icons.warning_amber
                                  : Icons.check_circle,
                              size: 14,
                              color: overdueNow
                                  ? AppColors.error
                                  : AppColors.success,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              overdueNow
                                  ? 'Overdue'
                                  : homework.status.name.capitalize(),
                              style: TextStyle(
                                fontSize: 12,
                                color: overdueNow
                                    ? AppColors.error
                                    : AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
