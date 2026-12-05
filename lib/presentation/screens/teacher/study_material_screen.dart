import 'package:edu_connect/presentation/screens/admin/module_placeholder_screen.dart';
import 'package:flutter/material.dart';

/// There's no backing entity or repository for study materials anywhere in
/// this codebase yet, so — same honest treatment as Transport's not-yet-built
/// modules — this is a placeholder rather than UI wired to invented data.
class StudyMaterialScreen extends StatelessWidget {
  const StudyMaterialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderScreen(
      title: 'Study Materials',
      description: 'Upload and share notes, worksheets, and recordings with your class.',
      icon: Icons.folder_outlined,
    );
  }
}
