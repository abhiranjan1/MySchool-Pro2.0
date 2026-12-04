import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/parent_entity.dart';

class ParentModel extends ParentEntity {
  const ParentModel({
    required super.id,
    required super.userId,
    required super.schoolId,
    required super.firstName,
    required super.lastName,
    required super.isActive,
    super.phone,
    super.email,
    super.childrenIds = const [],
    super.address,
    super.occupation,
    super.relation,
    super.photoUrl,
    super.metadata = const {},
  });

  factory ParentModel.fromEntity(ParentEntity entity) {
    return ParentModel(
      id: entity.id,
      userId: entity.userId,
      schoolId: entity.schoolId,
      firstName: entity.firstName,
      lastName: entity.lastName,
      phone: entity.phone,
      email: entity.email,
      childrenIds: entity.childrenIds,
      address: entity.address,
      occupation: entity.occupation,
      relation: entity.relation,
      photoUrl: entity.photoUrl,
      isActive: entity.isActive,
      metadata: entity.metadata,
    );
  }

  factory ParentModel.fromJson(Map<String, dynamic> json) {
    return ParentModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      childrenIds: ModelSerialization.parseStringList(json['childrenIds']),
      address: json['address'] as String?,
      occupation: json['occupation'] as String?,
      relation: json['relation'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory ParentModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return ParentModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'schoolId': schoolId,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'childrenIds': childrenIds,
      'address': address,
      'occupation': occupation,
      'relation': relation,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'metadata': metadata,
    };
  }
}
