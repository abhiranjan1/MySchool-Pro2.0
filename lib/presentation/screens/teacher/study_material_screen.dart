import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:flutter/material.dart';

class StudyMaterialScreen extends StatelessWidget {
  const StudyMaterialScreen({super.key});

  static const _materials = [
    ('Algebra Ch.5 Notes', 'PDF · 2.4 MB', Icons.picture_as_pdf, 'Mathematics'),
    ('Quadratic Equations PPT', 'PPT · 5.1 MB', Icons.slideshow, 'Mathematics'),
    ('Science Lab Manual', 'PDF · 8.2 MB', Icons.science, 'Science'),
    ('Sample Question Paper', 'PDF · 1.1 MB', Icons.quiz, 'Mathematics'),
    (
      'Video: Trigonometry Intro',
      'MP4 · 45 min',
      Icons.play_circle,
      'Mathematics',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBar(
            hintText: 'Search materials...',
            leading: const Icon(Icons.search),
            trailing: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.filter_list)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _materials.length,
            itemBuilder: (context, i) {
              final m = _materials[i];
              return GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Icon(m.$3, color: AppColors.primary, size: 20),
                  ),
                  title: Text(m.$1),
                  subtitle: Text('${m.$4} · ${m.$2}'),
                  trailing: PopupMenuButton<String>(
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'share',
                        child: Text('Share with class'),
                      ),
                      const PopupMenuItem(
                        value: 'download',
                        child: Text('Download'),
                      ),
                    ],
                    onSelected: (_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${m.$1} — action queued')),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.tonalIcon(
              onPressed: () {},
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Material'),
            ),
          ),
        ),
      ],
    );
  }
}
