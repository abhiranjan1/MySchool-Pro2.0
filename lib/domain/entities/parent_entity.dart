/// Parent/guardian profile linked to one or more students.
class ParentEntity {
  const ParentEntity({
    required this.id,
    required this.userId,
    required this.schoolId,
    required this.firstName,
    required this.lastName,
    required this.isActive,
    this.phone,
    this.email,
    this.childrenIds = const [],
    this.address,
    this.occupation,
    this.relation,
    this.photoUrl,
    this.metadata = const {},
  });

  final String id;
  final String userId;
  final String schoolId;
  final String firstName;
  final String lastName;
  final String? phone;
  final String? email;
  final List<String> childrenIds;
  final String? address;
  final String? occupation;
  final String? relation;
  final String? photoUrl;
  final bool isActive;
  final Map<String, dynamic> metadata;

  String get fullName => '$firstName $lastName'.trim();

  ParentEntity copyWith({
    String? id,
    String? userId,
    String? schoolId,
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    List<String>? childrenIds,
    String? address,
    String? occupation,
    String? relation,
    String? photoUrl,
    bool? isActive,
    Map<String, dynamic>? metadata,
  }) {
    return ParentEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      schoolId: schoolId ?? this.schoolId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      childrenIds: childrenIds ?? this.childrenIds,
      address: address ?? this.address,
      occupation: occupation ?? this.occupation,
      relation: relation ?? this.relation,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      metadata: metadata ?? this.metadata,
    );
  }
}
