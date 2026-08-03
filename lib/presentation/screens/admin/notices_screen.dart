import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notices = [
      ('Parent-Teacher Meeting', 'Scheduled for 15 Aug · All classes', Icons.event),
      ('Annual Sports Day', 'Registrations open until Friday', Icons.sports),
      ('Fee Reminder', 'Term 2 fees due by 10 Aug', Icons.payments),
      ('Holiday Notice', 'Independence Day — school closed', Icons.celebration),
    ];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('New Notice'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: notices.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final n = notices[index];
          return GlassCard(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Icon(n.$3, color: AppColors.primary, size: 20),
              ),
              title: Text(n.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(n.$2),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          );
        },
      ),
    );
  }
}
