import 'dart:typed_data';

import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/services/storage_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Optional photo picker dropped into every "add person" form (Add Student,
/// Add Teacher, Add Staff, Add Parent). Shows a circular preview of whatever
/// was picked, or a placeholder person icon, with an "Add photo" / "Change" /
/// "Remove" row underneath.
///
/// Picking happens locally only — this widget never uploads anything. The
/// new person's real uid doesn't exist yet at the point this is shown (it's
/// only created once the enclosing form submits and calls
/// `CloudFunctionsService.createSchoolUser`), and the Storage path this app
/// uploads avatars to is keyed by uid. So the caller holds onto the [XFile]
/// via [onChanged], and once a uid exists, uploads it with
/// `StorageService.instance.uploadAvatarFile(...)` before saving the new
/// entity. If nothing is ever picked, [onChanged] is simply never called
/// with a non-null file, and the caller just omits `photoUrl` — exactly as
/// every one of these forms behaved before this widget existed.
class AvatarPickerField extends StatefulWidget {
  const AvatarPickerField({
    super.key,
    required this.onChanged,
    this.label = 'Photo (optional)',
  });

  final ValueChanged<XFile?> onChanged;
  final String label;

  @override
  State<AvatarPickerField> createState() => _AvatarPickerFieldState();
}

class _AvatarPickerFieldState extends State<AvatarPickerField> {
  XFile? _picked;
  Uint8List? _previewBytes;

  Future<void> _pick() async {
    if (AppConstants.useDemoMode || !StorageService.instance.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Photo upload needs a configured Firebase project — '
            'not available in demo mode.',
          ),
        ),
      );
      return;
    }

    final file = await StorageService.instance.pickImage();
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _picked = file;
      _previewBytes = bytes;
    });
    widget.onChanged(file);
  }

  void _clear() {
    setState(() {
      _picked = null;
      _previewBytes = null;
    });
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          backgroundImage: _previewBytes != null
              ? MemoryImage(_previewBytes!)
              : null,
          child: _previewBytes == null
              ? const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                  size: 28,
                )
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pick,
                    icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                    label: Text(_picked == null ? 'Add photo' : 'Change'),
                  ),
                  if (_picked != null)
                    TextButton(
                      onPressed: _clear,
                      child: const Text('Remove'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
