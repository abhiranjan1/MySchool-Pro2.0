import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/stat_card.dart';
import 'package:flutter/material.dart';

class OnlineClassTeacherScreen extends StatelessWidget {
  const OnlineClassTeacherScreen({super.key});

  static const _sessions = [
    ('10-A Mathematics', 'Today 4:00 PM', '32 enrolled', true),
    ('10-B Mathematics', 'Tomorrow 5:00 PM', '28 enrolled', false),
    ('9-A Revision', 'Fri 3:30 PM', '35 enrolled', false),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const StatCard(
          label: 'Live Sessions',
          value: '1',
          icon: Icons.videocam,
          trend: '10-A starts in 45 min',
        ),
        const SizedBox(height: 16),
        ..._sessions.map((s) {
          return GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: s.$4
                    ? AppColors.success.withValues(alpha: 0.15)
                    : AppColors.info.withValues(alpha: 0.15),
                child: Icon(
                  s.$4 ? Icons.live_tv : Icons.schedule,
                  color: s.$4 ? AppColors.success : AppColors.info,
                ),
              ),
              title: Text(s.$1),
              subtitle: Text('${s.$2} · ${s.$3}'),
              trailing: FilledButton.tonal(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        s.$4 ? 'Starting ${s.$1}...' : 'Session scheduled',
                      ),
                    ),
                  );
                },
                child: Text(s.$4 ? 'Start' : 'Schedule'),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Meeting Tools',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.screen_share, size: 18),
                    label: const Text('Share Screen'),
                    onPressed: () {},
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.mic, size: 18),
                    label: const Text('Mute All'),
                    onPressed: () {},
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.chat, size: 18),
                    label: const Text('Open Chat'),
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
