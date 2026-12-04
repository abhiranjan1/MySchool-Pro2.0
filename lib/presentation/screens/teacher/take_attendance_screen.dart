import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';

class TakeAttendanceScreen extends StatefulWidget {
  const TakeAttendanceScreen({super.key});

  @override
  State<TakeAttendanceScreen> createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends State<TakeAttendanceScreen> {
  String _selectedClass = '10-A';
  DateTime _selectedDate = DateTime.now();
  final Map<String, bool> _attendance = {
    'Rohan Mehta': true,
    'Ananya Patel': true,
    'Kabir Singh': false,
    'Isha Verma': true,
    'Dev Sharma': true,
    'Priya Nair': true,
    'Arjun Das': false,
    'Sneha Rao': true,
  };

  int get _presentCount => _attendance.values.where((v) => v).length;
  int get _absentCount => _attendance.length - _presentCount;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _markAll(bool present) {
    setState(() {
      for (final key in _attendance.keys) {
        _attendance[key] = present;
      }
    });
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Attendance submitted for $_selectedClass — $_presentCount present, $_absentCount absent',
        ),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(label: 'Undo', onPressed: () {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: DropdownMenu<String>(
                  initialSelection: _selectedClass,
                  label: const Text('Class'),
                  dropdownMenuEntries: const [
                    DropdownMenuEntry(value: '10-A', label: '10-A'),
                    DropdownMenuEntry(value: '10-B', label: '10-B'),
                    DropdownMenuEntry(value: '9-A', label: '9-A'),
                  ],
                  onSelected: (v) =>
                      setState(() => _selectedClass = v ?? _selectedClass),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                tooltip: 'Select date',
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Present',
                  value: '$_presentCount',
                  icon: Icons.check_circle,
                  trend:
                      '${((_presentCount / _attendance.length) * 100).round()}%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Absent',
                  value: '$_absentCount',
                  icon: Icons.cancel,
                  trend: _absentCount == 0 ? 'All in!' : 'Review',
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => _markAll(true),
                icon: const Icon(Icons.done_all, size: 18),
                label: const Text('All Present'),
              ),
              TextButton.icon(
                onPressed: () => _markAll(false),
                icon: const Icon(Icons.clear_all, size: 18),
                label: const Text('All Absent'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _attendance.length,
            itemBuilder: (context, index) {
              final entry = _attendance.entries.elementAt(index);
              final isPresent = entry.value;
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: isPresent
                          ? AppColors.success.withValues(alpha: 0.15)
                          : AppColors.error.withValues(alpha: 0.15),
                      child: Text(
                        entry.key.substring(0, 1),
                        style: TextStyle(
                          color: isPresent
                              ? AppColors.success
                              : AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.key,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Roll ${1040 + index} · $_selectedClass',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('P'),
                          icon: Icon(Icons.check, size: 16),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text('A'),
                          icon: Icon(Icons.close, size: 16),
                        ),
                      ],
                      selected: {isPresent},
                      onSelectionChanged: (s) =>
                          setState(() => _attendance[entry.key] = s.first),
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send),
              label: const Text('Submit Attendance'),
            ),
          ),
        ),
      ],
    );
  }
}
