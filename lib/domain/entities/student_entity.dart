/// Student profile linked to a [UserEntity] account.
class StudentEntity {
  const StudentEntity({
    required this.id,
    required this.userId,
    required this.schoolId,
    required this.admissionNumber,
    required this.firstName,
    required this.lastName,
    required this.classId,
    required this.sectionId,
    required this.isActive,
    required this.createdAt,
    this.rollNumber,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.address,
    this.phone,
    this.parentIds = const [],
    this.photoUrl,
    this.metadata = const {},
  });

  final String id;
  final String userId;
  final String schoolId;
  final String admissionNumber;
  final String firstName;
  final String lastName;
  final String classId;
  final String sectionId;
  final String? rollNumber;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String? address;

  /// The student's own mobile number (distinct from a parent's — see
  /// `ParentEntity.phone`), used to text them their own login credentials.
  final String? phone;
  final List<String> parentIds;
  final String? photoUrl;
  final bool isActive;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  String get fullName => '$firstName $lastName'.trim();

  StudentEntity copyWith({
    String? id,
    String? userId,
    String? schoolId,
    String? admissionNumber,
    String? firstName,
    String? lastName,
    String? classId,
    String? sectionId,
    String? rollNumber,
    DateTime? dateOfBirth,
    String? gender,
    String? bloodGroup,
    String? address,
    String? phone,
    List<String>? parentIds,
    String? photoUrl,
    bool? isActive,
    DateTime? createdAt,
    Map<String, dynamic>? metadata,
  }) {
    return StudentEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      schoolId: schoolId ?? this.schoolId,
      admissionNumber: admissionNumber ?? this.admissionNumber,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      rollNumber: rollNumber ?? this.rollNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      parentIds: parentIds ?? this.parentIds,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      metadata: metadata ?? this.metadata,
    );
  }
}
