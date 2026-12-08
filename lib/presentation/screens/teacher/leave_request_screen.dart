import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/leave_request_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/leave_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TeacherLeaveRequestScreen extends ConsumerStatefulWidget {
  const TeacherLeaveRequestScreen({super.key});

  @override
  ConsumerState<TeacherLeaveRequestScreen> createState() =>
      _TeacherLeaveRequestScreenState();
}

class _TeacherLeaveRequestScreenState
    extends ConsumerState<TeacherLeaveRequestScreen> {
  String _leaveType = 'casual';
  DateTime? _from;
  DateTime? _to;
  final _reason = TextEditingController();

  static const _leaveTypes = {
    'casual': 'Casual Leave',
    'sick': 'Sick Leave',
    'earned': 'Earned Leave',
  };

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isFrom) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => isFrom ? _from = picked : _to = picked);
    }
  }

  bool _submitting = false;

  Future<void> _submit() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;
    if (_from == null || _to == null) {
      context.showErrorSnackBar('Pick a start and end date');
      return;
    }
    if (_reason.text.trim().isEmpty) {
      context.showErrorSnackBar('Reason is required');
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(leaveRequestsProvider.notifier).submit(
            requesterId: currentUser.id,
            requesterName: currentUser.displayName,
            requesterRole: 'teacher',
            leaveType: _leaveType,
            startDate: _from!,
            endDate: _to!,
            reason: _reason.text.trim(),
          );
      if (!mounted) return;
      setState(() {
        _from = null;
        _to = null;
        _reason.clear();
      });
      context.showSuccessSnackBar('Leave request submitted for approval');
    } catch (e) {
      if (!mounted) return;
      context.showErrorSnackBar('Could not submit request: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final myRequestsAsync = currentUser == null
        ? const AsyncValue<List<LeaveRequestEntity>>.data(<LeaveRequestEntity>[])
        : ref.watch(myLeaveRequestsProvider(currentUser.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apply for Leave',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _leaveType,
                decoration: const InputDecoration(labelText: 'Leave Type'),
                items: _leaveTypes.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (v) => setState(() => _leaveType = v ?? _leaveType),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _from == null
                            ? 'From'
                            : '${_from!.day}/${_from!.month}',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        _to == null ? 'To' : '${_to!.day}/${_to!.month}',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Reason',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(_submitting ? 'Submitting...' : 'Submit Request'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Recent Requests', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        myRequestsAsync.when(
          loading: () => const ShimmerList(padding: EdgeInsets.only(top: 4)),
          error: (error, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Could not load requests: $error'),
          ),
          data: (myRequests) {
            if (myRequests.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No leave requests yet.'),
              );
            }
            return Column(
              children: myRequests
                  .map(
                    (r) => _historyTile(
                      _leaveTypes[r.leaveType] ?? r.leaveType,
                      '${r.startDate.day}/${r.startDate.month} – ${r.endDate.day}/${r.endDate.month}',
                      r.status,
                      _statusColor(r.status),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _historyTile(
    String type,
    String dates,
    LeaveRequestStatus status,
    Color color,
  ) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(type),
        subtitle: Text(dates),
        trailing: Chip(
          label: Text(
            status.name.capitalize(),
            style: TextStyle(color: color, fontSize: 12),
          ),
          backgroundColor: color.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}
