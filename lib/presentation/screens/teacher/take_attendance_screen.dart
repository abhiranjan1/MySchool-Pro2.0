import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class TakeAttendanceScreen extends StatefulWidget {
  const TakeAttendanceScreen({super.key});

  @override
  State<TakeAttendanceScreen> createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends State<TakeAttendanceScreen> {
  String _selectedClass = '10-A';
  final Map<String, bool> _attendance = {
    'Rohan Mehta': true,
    'Ananya Patel': true,
    'Kabir Singh': false,
    'Isha Verma': true,
    'Dev Sharma': true,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownMenu<String>(
            initialSelection: _selectedClass,
            label: const Text('Class'),
            dropdownMenuEntries: const [
              DropdownMenuEntry(value: '10-A', label: '10-A'),
              DropdownMenuEntry(value: '10-B', label: '10-B'),
              DropdownMenuEntry(value: '9-A', label: '9-A'),
            ],
            onSelected: (v) => setState(() => _selectedClass = v ?? _selectedClass),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _attendance.entries.map((e) {
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: SwitchListTile(
                  title: Text(e.key),
                  subtitle: Text(_selectedClass),
                  value: e.value,
                  onChanged: (v) => setState(() => _attendance[e.key] = v),
                ),
              );
            }).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Attendance saved')),
              );
            },
            child: const Text('Submit Attendance'),
          ),
        ),
      ],
    );
  }
}
