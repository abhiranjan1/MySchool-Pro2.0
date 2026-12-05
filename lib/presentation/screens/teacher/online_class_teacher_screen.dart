import 'package:edu_connect/presentation/screens/admin/module_placeholder_screen.dart';
import 'package:flutter/material.dart';

/// There's no backing entity or repository for online/live classes anywhere
/// in this codebase yet, so — same honest treatment as Transport's
/// not-yet-built modules — this is a placeholder rather than UI wired to
/// invented data.
class OnlineClassTeacherScreen extends StatelessWidget {
  const OnlineClassTeacherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Online Class',
      description: 'Schedule and host live sessions with your students.',
      icon: Icons.videocam_outlined,
    );
  }
}
