import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/responsive_layout.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/providers/attendance_provider.dart';
import 'package:edu_connect/presentation/providers/fee_provider.dart';
import 'package:edu_connect/presentation/providers/notice_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:edu_connect/presentation/providers/teacher_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

class _ActivityItem {
  _ActivityItem(this.title, this.subtitle, this.at);
  final String title;
  final String subtitle;
  final DateTime at;
}

String _timeAgo(DateTime at) {
  final diff = DateTime.now().difference(at);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

String _formatLakhs(double amount) {
  if (amount >= 100000) {
    return '₹${(amount / 100000).toStringAsFixed(1)}L';
  }
  if (amount >= 1000) {
    return '₹${(amount / 1000).toStringAsFixed(1)}K';
  }
  return '₹${amount.toStringAsFixed(0)}';
}

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsRow(context, ref),
          const SizedBox(height: 24),
          Text(
            'Quick Modules',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildModulesGrid(context),
          const SizedBox(height: 24),
          responsiveValue(
            context,
            phone: Column(
              children: [
                _buildChart(context, ref),
                const SizedBox(height: 16),
                _buildRecentActivity(context, ref),
              ],
            ),
            tablet: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: _buildChart(context, ref)),
                const SizedBox(width: 16),
                Expanded(child: _buildRecentActivity(context, ref)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, WidgetRef ref) {
    final studentsAsync = ref.watch(studentListProvider);
    final teachersAsync = ref.watch(teacherListProvider);
    final attendanceAsync = ref.watch(attendanceProvider);
    final feesAsync = ref.watch(feeListProvider);

    final studentCount = studentsAsync.valueOrNull?.length;
    final teacherCount = teachersAsync.valueOrNull?.length;
    final attendancePct =
        attendanceAsync.valueOrNull?.stats.attendancePercentage;
    final totalCollected = feesAsync.valueOrNull?.fold<double>(
      0,
      (sum, f) => sum + f.paidAmount,
    );

    final stats = [
      (
        label: 'Students',
        value: studentCount == null ? '—' : '$studentCount',
        icon: FontAwesomeIcons.userGraduate.data,
        trend: null as String?,
      ),
      (
        label: 'Teachers',
        value: teacherCount == null ? '—' : '$teacherCount',
        icon: FontAwesomeIcons.chalkboardUser.data,
        trend: null as String?,
      ),
      (
        label: 'Attendance',
        value: attendancePct == null
            ? '—'
            : '${attendancePct.toStringAsFixed(1)}%',
        icon: FontAwesomeIcons.clipboardCheck.data,
        trend: 'Today',
      ),
      (
        label: 'Fee Collection',
        value: totalCollected == null ? '—' : _formatLakhs(totalCollected),
        icon: FontAwesomeIcons.moneyBillWave.data,
        trend: null as String?,
      ),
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
          childAspectRatio: responsiveValue(context, phone: 1.3, tablet: 2.2),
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
      (label: 'Students', icon: FontAwesomeIcons.userGraduate.data, path: '/admin/students'),
      (label: 'Teachers', icon: FontAwesomeIcons.chalkboardUser.data, path: '/admin/teachers'),
      (label: 'Attendance', icon: FontAwesomeIcons.clipboardCheck.data, path: '/admin/attendance'),
      (label: 'Fees', icon: FontAwesomeIcons.moneyBillWave.data, path: '/admin/fees'),
      (label: 'Exams', icon: FontAwesomeIcons.fileLines.data, path: '/admin/exams'),
      (
        label: 'Transport',
        icon: FontAwesomeIcons.busSimple.data,
        path: '/admin/transport',
      ),
      (label: 'Library', icon: FontAwesomeIcons.bookOpen.data, path: '/admin/library'),
      (label: 'Analytics', icon: FontAwesomeIcons.chartLine.data, path: '/admin/analytics'),
      (
        label: 'Leave Requests',
        icon: FontAwesomeIcons.calendarXmark.data,
        path: '/admin/leave',
      ),
      (
        label: 'Classes & Sections',
        icon: FontAwesomeIcons.sitemap.data,
        path: '/admin/classes',
      ),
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
          // FittedBox scales the icon+label block down to fit the tile
          // instead of letting it overflow — needed for longer labels like
          // "Classes & Sections" (which wraps to 2 lines) on the 3-column
          // phone layout: at that width the icon + gap + wrapped text no
          // longer fit the GridView's fixed childAspectRatio-derived height,
          // which threw a "RenderFlex overflowed by 13 pixels" error in
          // production (confirmed via the login_flow_test.dart regression
          // test once its unrelated demo-login/Firestore bug was fixed —
          // that bug was hiding this one, since the dashboard was never
          // actually reached by any automated test before now).
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
          ),
        );
      },
    );
  }

  Widget _buildChart(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);

    final spots = <FlSpot>[];
    final fees = feesAsync.valueOrNull;
    if (fees != null && fees.isNotEmpty) {
      final now = DateTime.now();
      for (var i = 6; i >= 0; i--) {
        final day = now.subtract(Duration(days: i));
        final collectedThatDay = fees
            .where(
              (f) =>
                  f.paidAt != null &&
                  f.paidAt!.year == day.year &&
                  f.paidAt!.month == day.month &&
                  f.paidAt!.day == day.day,
            )
            .fold<double>(0, (sum, f) => sum + f.paidAmount);
        spots.add(FlSpot((6 - i).toDouble(), collectedThatDay));
      }
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Fee Collection (7 days)',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: spots.isEmpty
                ? const Center(child: Text('No data yet'))
                : LineChart(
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
                          spots: spots,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, WidgetRef ref) {
    final feesAsync = ref.watch(feeListProvider);
    final studentsAsync = ref.watch(studentListProvider);
    final noticesAsync = ref.watch(noticeListProvider);

    final items = <_ActivityItem>[];

    final students = studentsAsync.valueOrNull ?? const [];
    for (final f in feesAsync.valueOrNull ?? const []) {
      if (f.paidAt != null) {
        final studentMatches = students.where(
          (s) => s.id == f.studentId,
        );
        final name = studentMatches.isEmpty
            ? f.studentId
            : studentMatches.first.fullName;
        items.add(
          _ActivityItem(
            'Fee payment received',
            '$name · ₹${f.paidAmount.toStringAsFixed(0)}',
            f.paidAt!,
          ),
        );
      }
    }

    for (final s in studentsAsync.valueOrNull ?? const []) {
      items.add(
        _ActivityItem(
          'New admission',
          '${s.fullName} · ${s.classId}',
          s.createdAt,
        ),
      );
    }

    for (final n in noticesAsync.valueOrNull ?? const []) {
      items.add(_ActivityItem('Notice published', n.title, n.publishedAt));
    }

    items.sort((a, b) => b.at.compareTo(a.at));
    final topItems = items.take(4).toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activity',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (topItems.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No recent activity yet.'),
            )
          else
            for (final item in topItems)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Icon(
                    FontAwesomeIcons.bolt.data,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(item.title, style: const TextStyle(fontSize: 14)),
                subtitle: Text(item.subtitle),
                trailing: Text(
                  _timeAgo(item.at),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
        ],
      ),
    );
  }
}
