import 'package:edu_connect/core/services/cloud_functions_service.dart';
import 'package:edu_connect/core/services/storage_service.dart';
import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/avatar_picker_field.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/domain/entities/parent_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/parent_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:edu_connect/presentation/providers/student_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Admission form: creates the student's record AND their real login (and,
/// optionally, a real login for their parent) in one step.
///
/// Previously this only ever wrote a StudentEntity with a fake placeholder
/// userId ('user_student_...') and stuffed the parent's name/phone/email
/// into a free-form metadata map — nobody admitted this way could actually
/// sign in, and no ParentEntity was ever created, so the Parents screen
/// (which only ever lists parents, with no "add" of its own) stayed empty.
class AdmissionScreen extends ConsumerStatefulWidget {
  const AdmissionScreen({super.key});

  @override
  ConsumerState<AdmissionScreen> createState() => _AdmissionScreenState();
}

class _AdmissionScreenState extends ConsumerState<AdmissionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _studentEmailController = TextEditingController();
  final _studentPasswordController = TextEditingController();
  final _studentPhoneController = TextEditingController();
  final _parentNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _parentPasswordController = TextEditingController();
  final _addressController = TextEditingController();

  String? _selectedClass;
  String? _selectedSection;
  bool _submitting = false;
  XFile? _studentPhoto;
  XFile? _parentPhoto;
  // Bumped after a successful submission so the AvatarPickerField widgets
  // below (keyed on this) get fresh state and drop their previews, instead
  // of still showing the just-admitted student's photo for the next one.
  int _photoResetGeneration = 0;

  @override
  void dispose() {
    _fullNameController.dispose();
    _dobController.dispose();
    _studentEmailController.dispose();
    _studentPasswordController.dispose();
    _studentPhoneController.dispose();
    _parentNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _parentPasswordController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedClass == null || _selectedSection == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select class and section')),
      );
      return;
    }

    setState(() => _submitting = true);

    final nameParts = _fullNameController.text.trim().split(' ');
    final firstName = nameParts.first;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    final now = DateTime.now();
    final newId = 'student_${now.millisecondsSinceEpoch}';
    final schoolId = ref.read(currentSchoolIdProvider);

    try {
      // 1. Create the student's real login first, so the student record
      // can carry their actual uid instead of a placeholder.
      final studentUid = await CloudFunctionsService.instance.createSchoolUser(
        role: 'student',
        name: _fullNameController.text.trim(),
        email: _studentEmailController.text.trim(),
        password: _studentPasswordController.text,
        phone: _studentPhoneController.text.trim().isEmpty
            ? null
            : _studentPhoneController.text.trim(),
      );

      // 2. Optionally create the parent's login + profile too, if their
      // email and a password were given.
      String? parentUid;
      if (_emailController.text.trim().isNotEmpty &&
          _parentPasswordController.text.isNotEmpty) {
        parentUid = await CloudFunctionsService.instance.createSchoolUser(
          role: 'parent',
          name: _parentNameController.text.trim().isEmpty
              ? '${_fullNameController.text.trim()}\'s Parent'
              : _parentNameController.text.trim(),
          email: _emailController.text.trim(),
          password: _parentPasswordController.text,
          phone: _phoneController.text.trim(),
        );
      }

      // 3. Upload the optional photos now that real uids exist for them —
      // Storage paths and the users/{uid} doc this writes photoUrl onto are
      // both keyed by uid, so this has to happen after step 1 (and 2), not
      // before. A failed/skipped upload just means no photoUrl, same as if
      // nothing had been picked at all.
      String? studentPhotoUrl;
      if (_studentPhoto != null) {
        studentPhotoUrl = await StorageService.instance.uploadAvatarFile(
          schoolId: schoolId,
          userId: studentUid,
          file: _studentPhoto!,
        );
      }
      String? parentPhotoUrl;
      if (parentUid != null && _parentPhoto != null) {
        parentPhotoUrl = await StorageService.instance.uploadAvatarFile(
          schoolId: schoolId,
          userId: parentUid,
          file: _parentPhoto!,
        );
      }

      final student = StudentEntity(
        id: newId,
        userId: studentUid,
        schoolId: schoolId,
        admissionNumber: 'ADM${now.millisecondsSinceEpoch}',
        firstName: firstName,
        lastName: lastName,
        classId: 'class_${_selectedClass!.toLowerCase()}',
        sectionId: 'section_${_selectedSection!.toLowerCase()}',
        isActive: true,
        createdAt: now,
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        phone: _studentPhoneController.text.trim().isEmpty
            ? null
            : _studentPhoneController.text.trim(),
        parentIds: parentUid == null ? const [] : ['parent_$parentUid'],
        photoUrl: studentPhotoUrl,
        metadata: {
          'parentName': _parentNameController.text.trim(),
          'parentPhone': _phoneController.text.trim(),
          'parentEmail': _emailController.text.trim(),
          'dateOfBirth': _dobController.text.trim(),
        },
      );

      await ref.read(studentListProvider.notifier).addStudent(student);

      if (parentUid != null) {
        final parentNameParts = _parentNameController.text.trim().isEmpty
            ? ['Parent']
            : _parentNameController.text.trim().split(' ');
        await ref.read(parentRepositoryProvider).createParent(
              ParentEntity(
                id: 'parent_$parentUid',
                userId: parentUid,
                schoolId: schoolId,
                firstName: parentNameParts.first,
                lastName: parentNameParts.length > 1
                    ? parentNameParts.sublist(1).join(' ')
                    : '',
                phone: _phoneController.text.trim().isEmpty
                    ? null
                    : _phoneController.text.trim(),
                email: _emailController.text.trim(),
                childrenIds: [newId],
                photoUrl: parentPhotoUrl,
                isActive: true,
              ),
            );
        ref.invalidate(parentListProvider);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            parentUid != null
                ? '${student.fullName} admitted — student and parent logins created'
                : '${student.fullName} admitted — student login created',
          ),
        ),
      );
      _formKey.currentState?.reset();
      _fullNameController.clear();
      _dobController.clear();
      _studentEmailController.clear();
      _studentPasswordController.clear();
      _parentNameController.clear();
      _phoneController.clear();
      _emailController.clear();
      _parentPasswordController.clear();
      _addressController.clear();
      setState(() {
        _selectedClass = null;
        _selectedSection = null;
        _studentPhoto = null;
        _parentPhoto = null;
        _photoResetGeneration++;
      });
    } on CloudFunctionsUnavailable catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not create login: $e')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Admission failed: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final schoolAsync = ref.watch(currentSchoolProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'New Admission',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fill in student details for enrollment',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Student Information',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                AvatarPickerField(
                  key: ValueKey('student-photo-$_photoResetGeneration'),
                  label: "Student's photo (optional)",
                  onChanged: (file) => _studentPhoto = file,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fullNameController,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Full name is required'
                      : null,
                ),
                const SizedBox(height: 12),
                schoolAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Could not load classes: $e'),
                  data: (school) {
                    final classes = school?.classes ?? const [];
                    final sections = school?.sections ?? const [];
                    if (classes.isEmpty || sections.isEmpty) {
                      return Text(
                        'No classes/sections set up yet. Go to '
                        '"Classes & Sections" from the dashboard to add them '
                        'before admitting students.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
                      );
                    }
                    return Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedClass,
                            decoration: const InputDecoration(labelText: 'Class'),
                            items: classes
                                .map(
                                  (c) =>
                                      DropdownMenuItem(value: c, child: Text(c)),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _selectedClass = v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedSection,
                            decoration: const InputDecoration(labelText: 'Section'),
                            items: sections
                                .map(
                                  (s) =>
                                      DropdownMenuItem(value: s, child: Text(s)),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _selectedSection = v),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dobController,
                  decoration: const InputDecoration(labelText: 'Date of Birth'),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(2012),
                      firstDate: DateTime(1990),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      _dobController.text =
                          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                    }
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'Student login',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'How the student will sign in to the app.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _studentEmailController,
                  decoration: const InputDecoration(labelText: "Student's email"),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return "Student's email is required";
                    if (!value.contains('@') || !value.contains('.')) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _studentPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Temporary password',
                    helperText: 'At least 6 characters.',
                  ),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _studentPhoneController,
                  decoration: const InputDecoration(
                    labelText: "Student's mobile number (optional)",
                    helperText: 'Their login and password are texted here.',
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Parent / Guardian',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Fill in the password too if they should also get a login '
                  'of their own — leave it blank to just record their '
                  'contact details for now.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                AvatarPickerField(
                  key: ValueKey('parent-photo-$_photoResetGeneration'),
                  label: "Parent's photo (optional)",
                  onChanged: (file) => _parentPhoto = file,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _parentNameController,
                  decoration: const InputDecoration(labelText: 'Parent Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: "Parent's mobile number",
                    helperText: 'Their login and password are texted here.',
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _parentPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Parent's password (optional)",
                    helperText: 'At least 6 characters, if set.',
                  ),
                  validator: (v) => (v != null && v.isNotEmpty && v.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Address',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Full Address'),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: const Text('Submit Admission'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
