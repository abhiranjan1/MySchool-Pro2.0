import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/domain/entities/school_entity.dart';
import 'package:flutter/material.dart';

/// One row in the Super Admin schools list: logo/initials, name, plan,
/// expiry warning, and the Active/Inactive toggle.
class SchoolTile extends StatelessWidget {
  const SchoolTile({
    super.key,
    required this.school,
    required this.onToggleActive,
    this.onTap,
  });

  final SchoolEntity school;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final expired = school.isExpired;
    return GlassCard(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            backgroundImage: school.logoUrl != null
                ? NetworkImage(school.logoUrl!)
                : null,
            child: school.logoUrl == null
                ? Text(
                    school.initials,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  school.name,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Chip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      label: Text(school.subscriptionPlan.displayName),
                      padding: EdgeInsets.zero,
                    ),
                    if (expired)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: AppColors.error.withValues(alpha: 0.12),
                        label: const Text(
                          'Expired',
                          style: TextStyle(color: AppColors.error),
                        ),
                        padding: EdgeInsets.zero,
                      )
                    else if (school.isExpiringSoon)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        backgroundColor: Colors.orange.withValues(alpha: 0.12),
                        label: const Text(
                          'Expiring soon',
                          style: TextStyle(color: Colors.orange),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Switch(value: school.isActive, onChanged: onToggleActive),
              Text(
                school.isActive ? 'Active' : 'Suspended',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: school.isActive ? Colors.green : AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
