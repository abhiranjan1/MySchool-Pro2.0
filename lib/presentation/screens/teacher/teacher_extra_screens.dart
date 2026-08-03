import 'package:edu_connect/presentation/screens/admin/module_placeholder_screen.dart';
import 'package:flutter/material.dart';

class TeacherMarksScreen extends StatelessWidget {
  const TeacherMarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Marks Entry',
      description: 'Enter and review student marks for assessments.',
      icon: Icons.grade,
      comingSoon: false,
      metrics: [
        ModuleMetric(label: 'Pending entries', value: '24', icon: Icons.pending),
        ModuleMetric(label: 'Published', value: '156', icon: Icons.check_circle),
      ],
    );
  }
}

class TeacherScheduleScreen extends StatelessWidget {
  const TeacherScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'My Schedule',
      description: 'View your weekly class timetable and free periods.',
      icon: Icons.schedule,
      comingSoon: false,
      metrics: [
        ModuleMetric(label: 'Classes today', value: '5', icon: Icons.class_),
        ModuleMetric(label: 'Free periods', value: '2', icon: Icons.free_breakfast),
      ],
    );
  }
}

class TeacherChatScreen extends StatelessWidget {
  const TeacherChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Messages',
      description: 'Chat with parents, students, and staff.',
      icon: Icons.chat,
      comingSoon: false,
      metrics: [
        ModuleMetric(label: 'Unread', value: '3', icon: Icons.mark_chat_unread),
        ModuleMetric(label: 'Groups', value: '6', icon: Icons.groups),
      ],
    );
  }
}
