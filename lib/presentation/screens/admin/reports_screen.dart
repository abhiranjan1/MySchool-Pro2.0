import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/pdf_export.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/certificate_provider.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _formatLakhs(double amount) {
  if (amount >= 100000) {
    return '₹${(amount / 100000).toStringAsFixed(1)}L';
  }
  if (amount >= 1000) {
    return '₹${(amount / 1000).toStringAsFixed(1)}K';
  }
  return '₹${amount.toStringAsFixed(0)}';
}

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(attendanceProvider);
    final feesAsync = ref.watch(feeListProvider);
    final certsAsync = ref.watch(certificateListProvider);

    final stats = attendanceAsync.valueOrNull?.stats;
    final attendancePct = stats?.attendancePercentage;
    final totalCollected = feesAsync.valueOrNull?.fold<double>(
      0,
      (sum, f) => sum + f.paidAmount,
    );

    final barCounts = stats == null
        ? const <String, int>{}
        : {
            'Present': stats.present,
            'Absent': stats.absent,
            'Late': stats.late,
            'Excused': stats.excused,
          };

    Future<void> exportAttendance() => PdfExport.present(
      fileName: 'attendance_summary',
      document: PdfExport.buildAttendanceReport(
        counts: barCounts,
        attendancePercentage: attendancePct,
      ),
    );

    Future<void> exportFees() => PdfExport.present(
      fileName: 'fee_summary',
      document: PdfExport.buildFeeSummaryReport(feesAsync.valueOrNull ?? []),
    );

    Future<void> exportAcademic() => PdfExport.present(
      fileName: 'academic_report',
      document: PdfExport.buildAcademicReport(
        attendanceCounts: barCounts,
        attendancePercentage: attendancePct,
        fees: feesAsync.valueOrNull ?? [],
        certificatesGenerated: certsAsync.valueOrNull?.length ?? 0,
      ),
    );

    Future<void> exportCustom(BuildContext context) async {
      final sections = await showDialog<Set<String>>(
        context: context,
        builder: (dialogContext) {
          final selected = <String>{'attendance', 'fees'};
          return StatefulBuilder(
            builder: (dialogContext, setState) {
              return AlertDialog(
                title: const Text('Custom Report'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CheckboxListTile(
                      title: const Text('Attendance'),
                      value: selected.contains('attendance'),
                      onChanged: (v) => setState(
                        () => v == true
                            ? selected.add('attendance')
                            : selected.remove('attendance'),
                      ),
                    ),
                    CheckboxListTile(
                      title: const Text('Fees'),
                      value: selected.contains('fees'),
                      onChanged: (v) => setState(
                        () => v == true
                            ? selected.add('fees')
                            : selected.remove('fees'),
                      ),
                    ),
                    CheckboxListTile(
                      title: const Text('Certificates'),
                      value: selected.contains('certificates'),
                      onChanged: (v) => setState(
                        () => v == true
                            ? selected.add('certificates')
                            : selected.remove('certificates'),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(dialogContext).pop(Set.of(selected)),
                    child: const Text('Generate'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (sections == null || sections.isEmpty || !context.mounted) return;
      await PdfExport.present(
        fileName: 'custom_report',
        document: PdfExport.buildAcademicReport(
          attendanceCounts: sections.contains('attendance') ? barCounts : const {},
          attendancePercentage: sections.contains('attendance')
              ? attendancePct
              : null,
          fees: sections.contains('fees') ? (feesAsync.valueOrNull ?? []) : const [],
          certificatesGenerated: sections.contains('certificates')
              ? (certsAsync.valueOrNull?.length ?? 0)
              : 0,
        ),
      );
    }
    final barLabels = barCounts.keys.toList();
    final maxBarValue = barCounts.values.isEmpty
        ? 1
        : barCounts.values.reduce((a, b) => a > b ? a : b);

    final feeSpots = <FlSpot>[];
    final fees = feesAsync.valueOrNull;
    if (fees != null && fees.isNotEmpty) {
      final now = DateTime.now();
      for (var i = 6; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final collected = fees
            .where(
              (f) =>
                  f.paidAt != null &&
                  f.paidAt!.year == day.year &&
                  f.paidAt!.month == day.month &&
                  f.paidAt!.day == day.day,
            )
            .fold<double>(0, (sum, f) => sum + f.paidAmount);
        feeSpots.add(FlSpot((6 - i).toDouble(), collected));
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.6,
          children: [
            const StatCard(
              label: 'Reports Generated',
              value: '48',
              icon: Icons.description,
              trend: '+6 this week',
            ),
            const StatCard(
              label: 'Scheduled',
              value: '6',
              icon: Icons.schedule,
              trend: 'Auto',
            ),
            StatCard(
              label: 'Attendance Avg',
              value: attendancePct == null
                  ? '—'
                  : '${attendancePct.toStringAsFixed(1)}%',
              icon: Icons.fact_check,
            ),
            StatCard(
              label: 'Fee Collection',
              value: totalCollected == null
                  ? '—'
                  : _formatLakhs(totalCollected),
              icon: Icons.payments,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Attendance Summary (Today)',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: SizedBox(
            height: 200,
            child: barLabels.isEmpty
                ? const Center(child: Text('No attendance data yet'))
                : BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      maxY: (maxBarValue + 2).toDouble(),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) => Text(
                              barLabels[v.toInt() % barLabels.length],
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < barLabels.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: barCounts[barLabels[i]]!.toDouble(),
                                color: AppColors.primary,
                                width: 20,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Fee Collection (7 days)',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: SizedBox(
            height: 180,
            child: feeSpots.isEmpty
                ? const Center(child: Text('No fee data yet'))
                : LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          color: AppColors.accent,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppColors.accent.withValues(alpha: 0.12),
                          ),
                          spots: feeSpots,
                        ),
                      ],
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Export Reports',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ExportChip(
              label: 'Attendance PDF',
              icon: Icons.picture_as_pdf,
              onPressed: exportAttendance,
            ),
            _ExportChip(
              label: 'Fee Summary PDF',
              icon: Icons.table_chart,
              onPressed: exportFees,
            ),
            _ExportChip(
              label: 'Academic Report',
              icon: Icons.school,
              onPressed: exportAcademic,
            ),
            _ExportChip(
              label: 'Custom Report',
              icon: Icons.tune,
              onPressed: () => exportCustom(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _ExportChip extends StatelessWidget {
  const _ExportChip({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label),
      onPressed: onPressed,
      backgroundColor: AppColors.primary.withValues(alpha: 0.08),
    );
  }
}
