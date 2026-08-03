/// Teacher profile linked to a [UserEntity] account.
class TeacherEntity {
  const TeacherEntity({
    required this.id,
    required this.userId,
    required this.schoolId,
    required this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.isActive,
    required this.joiningDate,
    this.subjects = const [],
    this.classIds = const [],
    this.sectionIds = const [],
    this.department,
    this.qualification,
    this.phone,
    this.email,
    this.photoUrl,
    this.metadata = const {},
  });

  final String id;
  final String userId;
  final String schoolId;
  final String employeeId;
  final String firstName;
  final String lastName;
  final List<String> subjects;
  final List<String> classIds;
  final List<String> sectionIds;
  final String? department;
  final String? qualification;
  final String? phone;
  final String? email;
  final String? photoUrl;
  final bool isActive;
  final DateTime joiningDate;
  final Map<String, dynamic> metadata;

  String get fullName => '$firstName $lastName'.trim();

  TeacherEntity copyWith({
    String? id,
    String? userId,
    String? schoolId,
    String? employeeId,
    String? firstName,
    String? lastName,
    List<String>? subjects,
    List<String>? classIds,
    List<String>? sectionIds,
    String? department,
    String? qualification,
    String? phone,
    String? email,
    String? photoUrl,
    bool? isActive,
    DateTime? joiningDate,
    Map<String, dynamic>? metadata,
  }) {
    return TeacherEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      schoolId: schoolId ?? this.schoolId,
      employeeId: employeeId ?? this.employeeId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      subjects: subjects ?? this.subjects,
      classIds: classIds ?? this.classIds,
      sectionIds: sectionIds ?? this.sectionIds,
      department: department ?? this.department,
      qualification: qualification ?? this.qualification,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      joiningDate: joiningDate ?? this.joiningDate,
      metadata: metadata ?? this.metadata,
    );
  }
}
