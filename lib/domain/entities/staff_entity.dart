/// Non-teaching staff member (accountant, librarian, receptionist, etc).
class StaffEntity {
  const StaffEntity({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.role,
    required this.department,
    required this.isActive,
    this.phone,
    this.email,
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
  final bool isActive;
  final bool isOnLeave;
  final Map<String, dynamic> metadata;

  StaffEntity copyWith({
    String? id,
    String? schoolId,
    String? name,
    String? role,
    String? department,
    String? phone,
    String? email,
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
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isActive: isActive ?? this.isActive,
      isOnLeave: isOnLeave ?? this.isOnLeave,
      metadata: metadata ?? this.metadata,
    );
  }
}
