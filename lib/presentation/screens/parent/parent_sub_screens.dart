import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:edu_connect/presentation/screens/shared/academic_widgets.dart';
import 'package:edu_connect/presentation/screens/shared/bus_tracking_view.dart';
import 'package:flutter/material.dart';

class ParentAttendanceScreen extends StatelessWidget {
  const ParentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Rohan Mehta',
          value: '96% this month',
          icon: Icons.fact_check,
        ),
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
    return MyStudentGate(
      builder: (context, studentId) => FeeStatementView(studentId: studentId),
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
    return MyStudentGate(
      builder: (context, studentId) => ReportCardView(studentId: studentId),
    );
  }
}

class ParentBusScreen extends StatelessWidget {
  const ParentBusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const BusTrackingView();
  }
}
