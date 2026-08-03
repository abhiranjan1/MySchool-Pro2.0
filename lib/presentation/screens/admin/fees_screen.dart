import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Collected Today', '₹1,24,500', AppColors.success),
      ('Pending', '₹8,42,000', AppColors.warning),
      ('Overdue', '₹1,15,200', AppColors.error),
    ];

    final recent = [
      ('Rohan Mehta', '₹12,500', 'Paid'),
      ('Ananya Patel', '₹11,800', 'Paid'),
      ('Kabir Singh', '₹14,200', 'Pending'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: rows
              .map(
                (r) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GlassCard(
                      child: Column(
                        children: [
                          Text(
                            r.$2,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: r.$3,
                              fontSize: 16,
                            ),
                          ),
                          Text(r.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        Text('Recent Transactions', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        ...recent.map(
          (r) => GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: Text(r.$1)),
                Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 12),
                Chip(
                  label: Text(r.$3, style: const TextStyle(fontSize: 11)),
                  backgroundColor: r.$3 == 'Paid'
                      ? AppColors.success.withValues(alpha: 0.15)
                      : AppColors.warning.withValues(alpha: 0.15),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
