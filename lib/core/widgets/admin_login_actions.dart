import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Shared "manage this person's login" actions for admin screens (Teachers,
/// Students, Parents, Staff): reset password and enable/disable, both
/// backed by the `resetUserPassword`/`setUserDisabled` Cloud Functions (see
/// functions/src/userManagement.ts) so they actually touch the Firebase Auth
/// account, not just a cosmetic flag.
///
/// Every admin list screen wants the exact same "..." menu next to each
/// person, so it lives here once rather than once per screen.
class AdminLoginActions {
  const AdminLoginActions._();

  /// A compact "..." button to drop into a list tile's trailing slot. Pass
  /// null for [userId] when this person has no real login yet (older
  /// records created before logins existed) — the menu still shows but each
  /// action explains why it can't proceed.
  static Widget menuButton({
    required BuildContext context,
    required WidgetRef ref,
    required String? userId,
    required String name,
    required bool isActive,
    required Future<void> Function(bool nowActive) onDisabledChanged,
  }) {
    final hasLogin = userId != null && userId.isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: !hasLogin
              ? '$name has no login yet'
              : isActive
              ? 'Login enabled — tap "⋮" to disable'
              : 'Login disabled — tap "⋮" to enable',
          child: Icon(
            !hasLogin
                ? FontAwesomeIcons.circleMinus.data
                : isActive
                ? FontAwesomeIcons.circleCheck.data
                : FontAwesomeIcons.ban.data,
            size: 18,
            color: !hasLogin
                ? AppColors.lightOnSurfaceVariant
                : isActive
                ? AppColors.success
                : AppColors.error,
          ),
        ),
        _menuButtonCore(
          context: context,
          ref: ref,
          userId: userId,
          name: name,
          isActive: isActive,
          onDisabledChanged: onDisabledChanged,
        ),
      ],
    );
  }

  static Widget _menuButtonCore({
    required BuildContext context,
    required WidgetRef ref,
    required String? userId,
    required String name,
    required bool isActive,
    required Future<void> Function(bool nowActive) onDisabledChanged,
  }) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) async {
        if (userId == null || userId.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '$name has no login on this account yet — nothing to $value.',
              ),
            ),
          );
          return;
        }
        if (value == 'reset') {
          await _resetPassword(context, uid: userId, name: name);
        } else if (value == 'toggle') {
          await _toggleDisabled(
            context,
            uid: userId,
            name: name,
            currentlyActive: isActive,
            onDisabledChanged: onDisabledChanged,
          );
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'reset', child: Text('Reset password')),
        PopupMenuItem(
          value: 'toggle',
          child: Text(isActive ? 'Disable login' : 'Enable login'),
        ),
      ],
    );
  }

  static Future<void> _resetPassword(
    BuildContext context, {
    required String uid,
    required String name,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset password?'),
        content: Text(
          "This generates a new temporary password for $name's login and "
          'texts it to their phone on file (if MSG91 is configured). '
          'Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final newPassword = await CloudFunctionsService.instance
          .resetUserPassword(uid: uid);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Password reset'),
          content: SelectableText(
            "$name's new temporary password is:\n\n$newPassword\n\n"
            'Share this with them if SMS delivery is not yet configured.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } on CloudFunctionsUnavailable catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not reset password: $e')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not reset password: $e')));
    }
  }

  static Future<void> _toggleDisabled(
    BuildContext context, {
    required String uid,
    required String name,
    required bool currentlyActive,
    required Future<void> Function(bool nowActive) onDisabledChanged,
  }) async {
    final willDisable = currentlyActive;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(willDisable ? 'Disable login?' : 'Enable login?'),
        content: Text(
          willDisable
              ? "$name will no longer be able to sign in (use this when they've "
                    'left the school). You can re-enable it any time.'
              : "$name will be able to sign in again.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(willDisable ? 'Disable' : 'Enable'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await CloudFunctionsService.instance.setUserDisabled(
        uid: uid,
        disabled: willDisable,
      );
      await onDisabledChanged(!willDisable);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            willDisable ? "$name's login disabled" : "$name's login enabled",
          ),
        ),
      );
    } on CloudFunctionsUnavailable catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update login: $e')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update login: $e')));
    }
  }
}
