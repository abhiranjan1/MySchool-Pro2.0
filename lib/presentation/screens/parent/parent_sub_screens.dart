import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/screens/admin/module_placeholder_screen.dart';
import 'package:flutter/material.dart';

class ParentAttendanceScreen extends StatelessWidget {
  const ParentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(label: 'Rohan Mehta', value: '96% this month', icon: Icons.fact_check),
        const SizedBox(height: 16),
        GlassCard(
          child: ListTile(
            title: const Text('Last absent'),
            subtitle: const Text('12 Jul 2026 — Approved leave'),
          ),
        ),
      ],
    );
  }
}

class ParentFeesScreen extends StatelessWidget {
  const ParentFeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Fee Payments',
      description: 'Pay school fees online and download receipts.',
      icon: Icons.payments,
      comingSoon: false,
      metrics: [
        ModuleMetric(label: 'Outstanding', value: '₹12,500', icon: Icons.warning_amber),
        ModuleMetric(label: 'Last paid', value: '₹12,500', icon: Icons.receipt),
      ],
    );
  }
}

class ParentHomeworkScreen extends StatelessWidget {
  const ParentHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        GlassCard(
          child: ListTile(
            title: Text('Algebra Worksheet'),
            subtitle: Text('Due tomorrow · Rohan'),
            trailing: Icon(Icons.assignment, color: AppColors.warning),
          ),
        ),
      ],
    );
  }
}

class ParentResultsScreen extends StatelessWidget {
  const ParentResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Academic Results',
      description: 'View report cards and exam performance.',
      icon: Icons.emoji_events,
      comingSoon: false,
      metrics: [
        ModuleMetric(label: 'Term 1 Avg', value: '89%', icon: Icons.grade),
        ModuleMetric(label: 'Rank', value: '12 / 42', icon: Icons.leaderboard),
      ],
    );
  }
}

class ParentBusScreen extends StatelessWidget {
  const ParentBusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bus Route 7', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              const Text('Driver: Rajesh Kumar · +91 98765 43210'),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: 0.65, color: AppColors.primary),
              const SizedBox(height: 8),
              const Text('ETA to stop: 8 min'),
            ],
          ),
        ),
      ],
    );
  }
}
