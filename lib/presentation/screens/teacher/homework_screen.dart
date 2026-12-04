import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class TeacherHomeworkScreen extends StatelessWidget {
  const TeacherHomeworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Algebra Worksheet Ch.5', '10-A', 'Due: Tomorrow'),
      ('Science Lab Report', '10-B', 'Due: Friday'),
      ('Essay: My Hero', '9-A', 'Due: Monday'),
    ];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add),
        label: const Text('Assign'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final item = items[index];
          return GlassCard(
            child: ListTile(
              title: Text(
                item.$1,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('${item.$2} · ${item.$3}'),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
    );
  }
}
