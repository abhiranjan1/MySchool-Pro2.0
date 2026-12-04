import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: const [
            StatCard(label: 'KPIs Tracked', value: '24', icon: Icons.analytics),
            StatCard(
              label: 'Alerts',
              value: '2',
              icon: Icons.notification_important,
              trendIsPositive: false,
              trend: 'Action',
            ),
            StatCard(
              label: 'Enrollment',
              value: '+8.2%',
              icon: Icons.trending_up,
              trend: 'YoY',
            ),
            StatCard(
              label: 'Retention',
              value: '96.4%',
              icon: Icons.verified,
              trend: 'Stable',
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Performance Overview',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: 35,
                    title: 'Academic',
                    color: AppColors.primary,
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 25,
                    title: 'Attendance',
                    color: AppColors.secondary,
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 20,
                    title: 'Fees',
                    color: AppColors.accent,
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: 20,
                    title: 'Other',
                    color: AppColors.info,
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Monthly Trends',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    spots: const [
                      FlSpot(0, 70),
                      FlSpot(1, 75),
                      FlSpot(2, 72),
                      FlSpot(3, 80),
                      FlSpot(4, 78),
                      FlSpot(5, 85),
                    ],
                  ),
                  LineChartBarData(
                    isCurved: true,
                    color: AppColors.accent,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    spots: const [
                      FlSpot(0, 60),
                      FlSpot(1, 65),
                      FlSpot(2, 68),
                      FlSpot(3, 70),
                      FlSpot(4, 74),
                      FlSpot(5, 78),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
