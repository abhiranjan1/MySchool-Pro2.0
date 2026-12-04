import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StatCard(
            label: 'Today\'s Classes',
            value: '5',
            icon: Icons.class_,
            trend: 'Next: 10-A Math at 9:00 AM',
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Attendance Pending',
                  value: '2',
                  icon: Icons.pending_actions,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Homework Due',
                  value: '8',
                  icon: Icons.assignment,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Quick Actions', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _actionChip(
                context,
                'Take Attendance',
                Icons.fact_check,
                '/teacher/attendance',
              ),
              _actionChip(
                context,
                'Assign Homework',
                Icons.assignment,
                '/teacher/homework',
              ),
              _actionChip(
                context,
                'Enter Marks',
                Icons.grade,
                '/teacher/marks',
              ),
              _actionChip(
                context,
                'Leave Request',
                Icons.beach_access,
                '/teacher/leave',
              ),
              _actionChip(
                context,
                'Study Materials',
                Icons.folder,
                '/teacher/materials',
              ),
              _actionChip(
                context,
                'Online Class',
                Icons.videocam,
                '/teacher/online-class',
              ),
              _actionChip(
                context,
                'Reports',
                Icons.assessment,
                '/teacher/reports',
              ),
            ],
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s Schedule',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _scheduleRow('9:00 AM', '10-A', 'Mathematics'),
                _scheduleRow('10:30 AM', '10-B', 'Mathematics'),
                _scheduleRow('1:00 PM', '9-A', 'Mathematics'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionChip(
    BuildContext context,
    String label,
    IconData icon,
    String path,
  ) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: AppColors.primary),
      label: Text(label),
      onPressed: () => context.go(path),
    );
  }

  Widget _scheduleRow(String time, String cls, String subject) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(
              time,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text('$cls · $subject')),
        ],
      ),
    );
  }
}
