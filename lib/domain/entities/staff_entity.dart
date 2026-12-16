/// Non-teaching staff member (accountant, librarian, receptionist, etc).
class StaffEntity {
  const StaffEntity({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.role,
    required this.department,
    required this.isActive,
    this.userId,
    this.phone,
    this.email,
    this.photoUrl,
    this.isOnLeave = false,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String name;
  final String role;
  final String department;
  final String? phone;
  final String? email;
  final String? photoUrl;
  final bool isActive;
  final bool isOnLeave;
  final Map<String, dynamic> metadata;

  /// The Firebase Auth uid of this staff member's own login, when one has
  /// been created for them (see createSchoolUser) — distinct from [id],
  /// which is this Firestore staff record's own doc id. Needed to target
  /// password-reset/enable-disable Cloud Functions, which operate on the
  /// Auth uid, not the staff record.
  final String? userId;

  StaffEntity copyWith({
    String? id,
    String? schoolId,
    String? name,
    String? role,
    String? department,
    String? userId,
    String? phone,
    String? email,
    String? photoUrl,
    bool? isActive,
    bool? isOnLeave,
    Map<String, dynamic>? metadata,
  }) {
    return StaffEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      name: name ?? this.name,
      role: role ?? this.role,
      department: department ?? this.department,
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      isOnLeave: isOnLeave ?? this.isOnLeave,
      metadata: metadata ?? this.metadata,
    );
  }
}
