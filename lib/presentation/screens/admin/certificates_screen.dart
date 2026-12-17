import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/module_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/core/utils/pdf_export.dart';
import 'package:edu_connect/domain/entities/certificate_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/certificate_provider.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class CertificatesScreen extends ConsumerWidget {
  const CertificatesScreen({super.key});

  static const _templates = [
    (Icons.school, 'Bonafide Certificate', 'Proof of enrollment'),
    (Icons.emoji_events, 'Achievement Certificate', 'Awards & competitions'),
    (Icons.assignment_turned_in, 'Transfer Certificate', 'School leaving'),
    (Icons.verified, 'Character Certificate', 'Conduct record'),
    (Icons.receipt_long, 'Fee Receipt', 'Payment confirmation'),
    (Icons.badge, 'ID Card', 'Student identity card'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certsAsync = ref.watch(certificateListProvider);
    final studentsAsync = ref.watch(studentListProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Generate Certificates',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Select a template to generate for a student',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.1,
          ),
          itemCount: _templates.length,
          itemBuilder: (_, i) {
            final t = _templates[i];
            return ModuleCard(
              icon: t.$1,
              title: t.$2,
              subtitle: t.$3,
              iconColor: AppColors.primary,
              onTap: () => _showGenerateDialog(
                context,
                ref,
                t.$2,
                studentsAsync.valueOrNull ?? const [],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Recently Generated',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        certsAsync.when(
          loading: () => const ShimmerList(itemCount: 3),
          error: (err, _) => EmptyState(
            icon: Icons.error_outline,
            title: 'Could not load certificates',
            message: '$err',
          ),
          data: (certs) {
            if (certs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No certificates generated yet.'),
              );
            }
            return Column(
              children: certs.map((c) {
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.description,
                      color: AppColors.primary,
                    ),
                    title: Text('${c.type} – ${c.studentName}'),
                    subtitle: Text(
                      'Generated ${DateFormat('MMM d, yyyy').format(c.generatedAt)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.download),
                      onPressed: () async {
                        final matches =
                            (studentsAsync.valueOrNull ??
                                    const <StudentEntity>[])
                                .where((s) => s.id == c.studentId);
                        final doc = await PdfExport.buildCertificateOrIdCard(
                          certificate: c,
                          student: matches.isEmpty ? null : matches.first,
                        );
                        await PdfExport.present(
                          fileName: '${c.type}_${c.studentName}'
                              .replaceAll(' ', '_'),
                          document: doc,
                        );
                      },
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  void _showGenerateDialog(
    BuildContext context,
    WidgetRef ref,
    String type,
    List<StudentEntity> students,
  ) {
    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No enrolled students yet — admit a student first from the '
            'Admission screen.',
          ),
        ),
      );
      return;
    }

    String? selectedStudentId = students.first.id;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Generate $type'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedStudentId,
                decoration: const InputDecoration(labelText: 'Student'),
                items: students
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(s.fullName),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => selectedStudentId = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selectedStudentId == null
                  ? null
                  : () {
                      final studentMatches = students.where(
                        (s) => s.id == selectedStudentId,
                      );
                      final student = studentMatches.isEmpty
                          ? null
                          : studentMatches.first;
                      final now = DateTime.now();
                      final currentUser = ref.read(currentUserProvider);
                      ref
                          .read(certificateListProvider.notifier)
                          .generate(
                            CertificateEntity(
                              id: '',
                              schoolId: ref.read(currentSchoolIdProvider),
                              studentId: selectedStudentId!,
                              studentName: student?.fullName ?? '',
                              type: type,
                              generatedAt: now,
                              generatedBy: currentUser?.id ?? 'unknown',
                            ),
                          );
                      Navigator.pop(ctx);
                    },
              child: const Text('Generate'),
            ),
          ],
        ),
      ),
    );
  }
}
