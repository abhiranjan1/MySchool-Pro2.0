import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/screens/admin/module_placeholder_screen.dart';
import 'package:flutter/material.dart';

class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(label: 'This Month', value: '22/23 days', icon: Icons.calendar_month, trend: '96% present'),
        const SizedBox(height: 16),
        ...['Mon', 'Tue', 'Wed', 'Thu', 'Fri'].map(
          (d) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(d),
              trailing: Icon(Icons.check_circle, color: AppColors.success),
            ),
          ),
        ),
      ],
    );
  }
}

class StudentHomeworkScreen extends StatelessWidget {
  const StudentHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: ListTile(
            title: const Text('Algebra Worksheet Ch.5'),
            subtitle: const Text('Due tomorrow · Mathematics'),
            trailing: Chip(label: const Text('Pending')),
          ),
        ),
        GlassCard(
          margin: const EdgeInsets.only(top: 8),
          child: ListTile(
            title: const Text('Science Lab Report'),
            subtitle: const Text('Due Friday · Science'),
            trailing: Chip(label: const Text('Pending')),
          ),
        ),
      ],
    );
  }
}

class StudentFeesScreen extends StatelessWidget {
  const StudentFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'My Fees',
      description: 'View fee statements and payment history.',
      icon: Icons.payments,
      comingSoon: false,
      metrics: [
        ModuleMetric(label: 'Paid', value: '₹24,500', icon: Icons.check),
        ModuleMetric(label: 'Due', value: '₹12,500', icon: Icons.schedule),
      ],
    );
  }
}

class StudentResultsScreen extends StatelessWidget {
  const StudentResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Term 1 Results', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _resultRow('Mathematics', '92'),
              _resultRow('Science', '88'),
              _resultRow('English', '85'),
              _resultRow('Hindi', '90'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _resultRow(String subject, String score) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(subject)),
          Text(score, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class StudentTimetableScreen extends StatelessWidget {
  const StudentTimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Timetable',
      description: 'Your weekly class schedule.',
      icon: Icons.calendar_month,
      comingSoon: false,
    );
  }
}

class StudentNoticesScreen extends StatelessWidget {
  const StudentNoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: ListTile(
            title: const Text('Sports Day Registration'),
            subtitle: const Text('Register by Friday'),
          ),
        ),
      ],
    );
  }
}
