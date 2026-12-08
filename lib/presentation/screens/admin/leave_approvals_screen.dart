import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/leave_request_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/leave_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Admin/principal screen to review and approve or reject leave requests
/// raised by teachers, staff, and students across the school.
///
/// Until this screen existed, [LeaveRequestsNotifier.setStatus] had no
/// caller anywhere in the app: teachers (and now students) could submit a
/// leave request, but nobody had any way to approve or reject it.
class AdminLeaveApprovalsScreen extends ConsumerWidget {
  const AdminLeaveApprovalsScreen({super.key});

  Color _statusColor(LeaveRequestStatus status) {
    switch (status) {
      case LeaveRequestStatus.approved:
        return AppColors.success;
      case LeaveRequestStatus.rejected:
        return AppColors.error;
      case LeaveRequestStatus.pending:
        return AppColors.warning;
    }
  }

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    LeaveRequestEntity request,
    LeaveRequestStatus status,
  ) async {
    final reviewer = ref.read(currentUserProvider);
    try {
      await ref
          .read(leaveRequestsProvider.notifier)
          .setStatus(request.id, status, reviewedBy: reviewer?.id);
      if (!context.mounted) return;
      context.showSuccessSnackBar(
        status == LeaveRequestStatus.approved
            ? 'Leave request approved'
            : 'Leave request rejected',
      );
    } catch (e) {
      if (!context.mounted) return;
      context.showErrorSnackBar('Could not update request: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(leaveRequestsProvider);

    return requestsAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load leave requests',
        message: '$error',
        isError: true,
        actionLabel: 'Retry',
        onAction: () => ref.read(leaveRequestsProvider.notifier).refresh(),
      ),
      data: (requests) {
        if (requests.isEmpty) {
          return const EmptyState(
            icon: Icons.event_available_outlined,
            title: 'No leave requests',
            message: 'Requests from teachers, staff, and students show up here.',
          );
        }

        final sorted = [...requests]..sort((a, b) {
            final pendingA = a.status == LeaveRequestStatus.pending;
            final pendingB = b.status == LeaveRequestStatus.pending;
            if (pendingA != pendingB) return pendingA ? -1 : 1;
            return b.startDate.compareTo(a.startDate);
          });

        return RefreshIndicator(
          onRefresh: () => ref.read(leaveRequestsProvider.notifier).refresh(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final r = sorted[index];
              final isPending = r.status == LeaveRequestStatus.pending;

              return GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.requesterName,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          Chip(
                            label: Text(
                              r.requesterRole.capitalize(),
                              style: const TextStyle(fontSize: 11),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${r.leaveType.capitalize()} · '
                        '${r.startDate.day}/${r.startDate.month} – '
                        '${r.endDate.day}/${r.endDate.month}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(r.reason),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Chip(
                            label: Text(
                              r.status.name.capitalize(),
                              style: TextStyle(
                                color: _statusColor(r.status),
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor: _statusColor(
                              r.status,
                            ).withValues(alpha: 0.12),
                          ),
                          const Spacer(),
                          if (isPending) ...[
                            TextButton(
                              onPressed: () => _decide(
                                context,
                                ref,
                                r,
                                LeaveRequestStatus.rejected,
                              ),
                              child: const Text('Reject'),
                            ),
                            const SizedBox(width: 4),
                            FilledButton(
                              onPressed: () => _decide(
                                context,
                                ref,
                                r,
                                LeaveRequestStatus.approved,
                              ),
                              child: const Text('Approve'),
                            ),
                          ],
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
    );
  }
}
