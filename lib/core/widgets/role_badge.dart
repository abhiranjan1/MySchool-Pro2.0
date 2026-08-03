import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Colored chip displaying a [UserRole].
class RoleBadge extends StatelessWidget {
  const RoleBadge({
    super.key,
    required this.role,
    this.compact = false,
  });

  final UserRole role;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = _colorForRole(role);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(compact ? 8 : 20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _iconForRole(role),
            size: compact ? 12 : 14,
            color: color,
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            role.displayName,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: compact ? 10 : 12,
                ),
          ),
        ],
      ),
    );
  }

  static Color _colorForRole(UserRole role) => switch (role) {
        UserRole.admin => AppColors.roleAdmin,
        UserRole.principal => AppColors.rolePrincipal,
        UserRole.teacher => AppColors.roleTeacher,
        UserRole.student => AppColors.roleStudent,
        UserRole.parent => AppColors.roleParent,
        UserRole.accountant => AppColors.roleAccountant,
        UserRole.librarian => AppColors.roleLibrarian,
        UserRole.transportManager => AppColors.roleTransport,
      };

  static IconData _iconForRole(UserRole role) => switch (role) {
        UserRole.admin => Icons.admin_panel_settings_outlined,
        UserRole.principal => Icons.school_outlined,
        UserRole.teacher => Icons.cast_for_education_outlined,
        UserRole.student => Icons.school_outlined,
        UserRole.parent => Icons.family_restroom_outlined,
        UserRole.accountant => Icons.account_balance_wallet_outlined,
        UserRole.librarian => Icons.local_library_outlined,
        UserRole.transportManager => Icons.directions_bus_outlined,
      };
}
