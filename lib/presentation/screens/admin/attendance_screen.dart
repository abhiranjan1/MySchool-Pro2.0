import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class AdminAttendanceScreen extends StatelessWidget {
  const AdminAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final classes = ['6-A', '7-B', '8-A', '9-C', '10-A', '11-B', '12-A'];
    final rates = [96, 91, 88, 94, 97, 89, 92];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _summary('Present', '1,174', AppColors.success),
              _summary('Absent', '74', AppColors.error),
              _summary('Rate', '94.2%', AppColors.primary),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(classes.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Class ${classes[i]}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(
                      value: rates[i] / 100,
                      backgroundColor: AppColors.lightOutline,
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${rates[i]}%'),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _summary(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        Text(label),
      ],
    );
  }
}
