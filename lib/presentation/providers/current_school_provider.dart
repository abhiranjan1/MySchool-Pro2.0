import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The signed-in user's own school id — the correct tenant scope for every
/// admin-side list provider (students, teachers, fees, library, ...).
///
/// Previously every one of those providers queried with the hardcoded
/// [MockData.schoolId] constant ('school_demo_001') directly, regardless of
/// which school the signed-in admin actually belongs to. That was invisible
/// while the only school in the project *was* 'school_demo_001', but as
/// soon as a second school exists (e.g. via the Super Admin "Add School"
/// flow), every admin screen for that new school either throws a Firestore
/// permission-denied error (security rules correctly check the caller's
/// real schoolId, which no longer matches the hardcoded constant) or, if
/// rules ever allowed it, would leak the demo school's data into a
/// different tenant's dashboard.
///
/// Falls back to [MockData.schoolId] only when nobody is signed in yet
/// (brief auth-bootstrap tick) or for a Super Admin, who belongs to no
/// single school.
final currentSchoolIdProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.schoolId ?? MockData.schoolId;
});
