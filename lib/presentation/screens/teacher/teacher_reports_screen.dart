import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';

class TeacherReportsScreen extends StatelessWidget {
  const TeacherReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Avg. Score',
                value: '84%',
                icon: Icons.grade,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: StatCard(
                label: 'Attendance',
                value: '93%',
                icon: Icons.fact_check,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Class Performance',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        GlassCard(
          child: Column(
            children: [
              _barRow('10-A', 0.88, AppColors.primary),
              _barRow('10-B', 0.82, AppColors.info),
              _barRow('9-A', 0.79, AppColors.accent),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Reports', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _reportTile(
          context,
          'Attendance Summary',
          'Monthly class-wise',
          Icons.fact_check,
        ),
        _reportTile(
          context,
          'Marks Analysis',
          'Subject-wise trends',
          Icons.analytics,
        ),
        _reportTile(
          context,
          'Homework Compliance',
          'Submission rates',
          Icons.assignment_turned_in,
        ),
        _reportTile(
          context,
          'Student Progress',
          'Individual reports',
          Icons.trending_up,
        ),
      ],
    );
  }

  Widget _barRow(String cls, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              cls,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('${(value * 100).round()}%'),
        ],
      ),
    );
  }

  Widget _reportTile(
    BuildContext context,
    String title,
    String sub,
    IconData icon,
  ) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Generating $title...')));
      },
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title),
        subtitle: Text(sub),
        trailing: const Icon(Icons.download),
      ),
    );
  }
}
