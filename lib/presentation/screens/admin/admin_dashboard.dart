import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/responsive_layout.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsRow(context),
          const SizedBox(height: 24),
          Text(
            'Quick Modules',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          _buildModulesGrid(context),
          const SizedBox(height: 24),
          responsiveValue(
            context,
            phone: Column(
              children: [
                _buildChart(context),
                const SizedBox(height: 16),
                _buildRecentActivity(context),
              ],
            ),
            tablet: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _buildChart(context)),
                const SizedBox(width: 16),
                Expanded(child: _buildRecentActivity(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    final stats = [
      (label: 'Students', value: '1,248', icon: Icons.people, trend: '+12 this month'),
      (label: 'Teachers', value: '86', icon: Icons.school, trend: '+3 new'),
      (label: 'Attendance', value: '94.2%', icon: Icons.fact_check, trend: 'Today'),
      (label: 'Fee Collection', value: '₹42.8L', icon: Icons.payments, trend: '+8.4%'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = responsiveValue(context, phone: 2, tablet: 4);
        return GridView.count(
          crossAxisCount: crossCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: responsiveValue(context, phone: 1.6, tablet: 2.2),
          children: stats
              .map(
                (s) => StatCard(
                  label: s.label,
                  value: s.value,
                  icon: s.icon,
                  trend: s.trend,
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildModulesGrid(BuildContext context) {
    final modules = [
      (label: 'Students', icon: Icons.people, path: '/admin/students'),
      (label: 'Teachers', icon: Icons.school, path: '/admin/teachers'),
      (label: 'Attendance', icon: Icons.fact_check, path: '/admin/attendance'),
      (label: 'Fees', icon: Icons.payments, path: '/admin/fees'),
      (label: 'Exams', icon: Icons.quiz, path: '/admin/exams'),
      (label: 'Transport', icon: Icons.directions_bus, path: '/admin/transport'),
      (label: 'Library', icon: Icons.local_library, path: '/admin/library'),
      (label: 'Analytics', icon: Icons.insights, path: '/admin/analytics'),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: responsiveValue(context, phone: 3, tablet: 4),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        final m = modules[index];
        return GlassCard(
          onTap: () => context.go(m.path),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(m.icon, color: AppColors.primary, size: 28),
              const SizedBox(height: 8),
              Text(
                m.label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChart(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attendance Trend',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                    spots: const [
                      FlSpot(0, 88),
                      FlSpot(1, 91),
                      FlSpot(2, 89),
                      FlSpot(3, 94),
                      FlSpot(4, 92),
                      FlSpot(5, 95),
                      FlSpot(6, 94),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    final items = [
      ('Fee payment received', 'Rohan Mehta · ₹12,500', '2m ago'),
      ('New admission', 'Ananya Patel · Class 5', '15m ago'),
      ('Bus route updated', 'Route 7 · Sector 21', '1h ago'),
      ('Notice published', 'Parent-Teacher Meet', '3h ago'),
    ];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          for (final item in items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: const Icon(Icons.bolt, size: 18, color: AppColors.primary),
              ),
              title: Text(item.$1, style: const TextStyle(fontSize: 14)),
              subtitle: Text(item.$2),
              trailing: Text(
                item.$3,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
