import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.roleParent.withValues(alpha: 0.15),
                  child: const Icon(
                    Icons.child_care,
                    color: AppColors.roleParent,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rohan Mehta',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text('Class 10-A · Green Valley School'),
                    ],
                  ),
                ),
                IconButton(icon: const Icon(Icons.swap_horiz), onPressed: null),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Attendance',
                  value: '96%',
                  icon: Icons.fact_check,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Fees Due',
                  value: '₹12.5K',
                  icon: Icons.payments,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Quick Links', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Pay Fees'),
                onPressed: () => context.go('/parent/fees'),
              ),
              ActionChip(
                label: const Text('Track Bus'),
                onPressed: () => context.go('/parent/bus'),
              ),
              ActionChip(
                label: const Text('View Results'),
                onPressed: () => context.go('/parent/results'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
