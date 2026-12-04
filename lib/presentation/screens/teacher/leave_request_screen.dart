import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class TeacherLeaveRequestScreen extends StatefulWidget {
  const TeacherLeaveRequestScreen({super.key});

  @override
  State<TeacherLeaveRequestScreen> createState() =>
      _TeacherLeaveRequestScreenState();
}

class _TeacherLeaveRequestScreenState extends State<TeacherLeaveRequestScreen> {
  String _leaveType = 'Casual Leave';
  DateTime? _from;
  DateTime? _to;
  final _reason = TextEditingController();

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

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Leave request submitted for approval'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              DropdownMenu<String>(
                initialSelection: _leaveType,
                label: const Text('Leave Type'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(
                    value: 'Casual Leave',
                    label: 'Casual Leave',
                  ),
                  DropdownMenuEntry(value: 'Sick Leave', label: 'Sick Leave'),
                  DropdownMenuEntry(
                    value: 'Earned Leave',
                    label: 'Earned Leave',
                  ),
                ],
                onSelected: (v) => setState(() => _leaveType = v ?? _leaveType),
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
                onPressed: _submit,
                icon: const Icon(Icons.send),
                label: const Text('Submit Request'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Recent Requests', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _historyTile(
          'Sick Leave',
          '2–3 Aug 2026',
          'Approved',
          AppColors.success,
        ),
        _historyTile(
          'Casual Leave',
          '15 Jul 2026',
          'Approved',
          AppColors.success,
        ),
        _historyTile(
          'Earned Leave',
          '1–5 Jun 2026',
          'Rejected',
          AppColors.error,
        ),
      ],
    );
  }

  Widget _historyTile(String type, String dates, String status, Color color) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(type),
        subtitle: Text(dates),
        trailing: Chip(
          label: Text(status, style: TextStyle(color: color, fontSize: 12)),
          backgroundColor: color.withValues(alpha: 0.12),
        ),
      ),
    );
  }
}
