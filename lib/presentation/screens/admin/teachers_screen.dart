import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class TeachersScreen extends StatelessWidget {
  const TeachersScreen({super.key});

  static const _teachers = [
    ('Priya Nair', 'Mathematics', '12 yrs'),
    ('Amit Joshi', 'Science', '8 yrs'),
    ('Neha Gupta', 'English', '6 yrs'),
    ('Rahul Desai', 'Hindi', '15 yrs'),
    ('Kavita Rao', 'Computer', '4 yrs'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.person_add),
        label: const Text('Add Teacher'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: _teachers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final t = _teachers[index];
          return GlassCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.secondary.withValues(alpha: 0.12),
                  child: Text(
                    t.$1[0],
                    style: const TextStyle(color: AppColors.secondary),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.$1,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text('${t.$2} · ${t.$3} experience'),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {},
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
