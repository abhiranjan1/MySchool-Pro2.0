import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/core/utils/class_section_ids.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/my_profile_provider.dart';
import 'package:edu_connect/presentation/providers/school_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Resolves a sensible default (classId, sectionId) for whoever is
/// currently signed in. Used the first time a class-scoped module
/// (Homework, Online Classes, Study Materials, ...) is loaded and no
/// class/section has been explicitly picked yet (empty-string sentinel).
///
/// - Student or parent: the signed-in student's (or parent's child's) own
///   class/section, via [myStudentProvider] — they should only ever default
///   to their own class, never a fixed demo class.
/// - Anyone else (teacher/admin/etc): the school's first defined class and
///   section, as a reasonable starting point for whichever picker UI
///   they're shown — the picker itself lets them switch to any other class.
///
/// Returns null when nothing sensible can be resolved yet (no linked
/// student record, or the school hasn't defined any classes/sections) —
/// callers should treat that as "show the relevant empty state" rather than
/// querying with blank ids.
Future<(String, String)?> resolveDefaultClassSection(Ref ref) async {
  final user = ref.read(currentUserProvider);
  if (user != null &&
      (user.role == UserRole.student || user.role == UserRole.parent)) {
    final student = await ref.read(myStudentProvider.future);
    if (student == null) return null;
    return (student.classId, student.sectionId);
  }

  final school = await ref.read(currentSchoolProvider.future);
  final classes = school?.classes ?? const [];
  final sections = school?.sections ?? const [];
  if (classes.isEmpty || sections.isEmpty) return null;
  return (classIdFor(classes.first), sectionIdFor(sections.first));
}
