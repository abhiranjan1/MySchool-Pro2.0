import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/utils/extensions.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

/// Read-only profile view for a single student, reached by tapping a row
/// on [StudentsScreen]. The student is passed in directly via `extra`
/// (already loaded by [studentListProvider]) rather than re-fetched by id,
/// since the list screen already holds the full entity.
class StudentDetailScreen extends StatelessWidget {
  const StudentDetailScreen({super.key, required this.student});

  final StudentEntity student;

  /// Formats a mock id like `class_10` / `section_a` into `Class 10` / `A`.
  String _prettifyClass(String id) {
    final parts = id.split('_');
    if (parts.length < 2) return id.capitalizeWords();
    final label = parts.first.capitalize();
    final value = parts.sublist(1).join(' ').toUpperCase();
    return '$label $value';
  }

  @override
  Widget build(BuildContext context) {
    final classLabel = _prettifyClass(student.classId);
    final sectionLabel = student.sectionId.split('_').last.toUpperCase();

    return Scaffold(
      appBar: AppBar(title: Text(student.fullName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  backgroundImage:
                      (student.photoUrl != null &&
                          student.photoUrl!.isNotEmpty)
                      ? NetworkImage(student.photoUrl!)
                      : null,
                  child:
                      (student.photoUrl == null || student.photoUrl!.isEmpty)
                      ? Text(
                          student.fullName.isNotEmpty
                              ? student.fullName[0]
                              : '?',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  student.fullName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$classLabel-$sectionLabel · Roll ${student.rollNumber ?? '—'}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Chip(
                  avatar: Icon(
                    student.isActive
                        ? FontAwesomeIcons.circleCheck.data
                        : FontAwesomeIcons.ban.data,
                    size: 16,
                    color: student.isActive
                        ? AppColors.success
                        : AppColors.error,
                  ),
                  label: Text(student.isActive ? 'Active' : 'Inactive'),
                  backgroundColor: student.isActive
                      ? AppColors.success.withValues(alpha: 0.15)
                      : AppColors.error.withValues(alpha: 0.12),
                  labelStyle: TextStyle(
                    color: student.isActive
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoSection(
            title: 'Academic',
            rows: [
              _InfoRow('Admission number', student.admissionNumber),
              _InfoRow('Class', classLabel),
              _InfoRow('Section', sectionLabel),
              _InfoRow('Roll number', student.rollNumber ?? '—'),
            ],
          ),
          const SizedBox(height: 12),
          _InfoSection(
            title: 'Personal',
            rows: [
              _InfoRow(
                'Date of birth',
                student.dateOfBirth == null
                    ? '—'
                    : DateFormat('MMM d, yyyy').format(student.dateOfBirth!),
              ),
              _InfoRow('Gender', student.gender ?? '—'),
              _InfoRow('Blood group', student.bloodGroup ?? '—'),
              _InfoRow('Address', student.address ?? '—'),
            ],
          ),
          const SizedBox(height: 12),
          _InfoSection(
            title: 'Guardians',
            rows: [
              _InfoRow(
                'Linked parents',
                student.parentIds.isEmpty
                    ? 'None linked'
                    : '${student.parentIds.length} linked',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoSection(
            title: 'Record',
            rows: [
              _InfoRow(
                'Admitted on',
                DateFormat('MMM d, yyyy').format(student.createdAt),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.title, required this.rows});

  final String title;
  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 8),
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      row.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.lightOnSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.value,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
