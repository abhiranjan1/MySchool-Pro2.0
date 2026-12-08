import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/domain/entities/school_entity.dart';

class SchoolModel extends SchoolEntity {
  const SchoolModel({
    required super.id,
    required super.name,
    required super.isActive,
    required super.createdAt,
    super.logoUrl,
    super.subscriptionPlan = SubscriptionPlan.trial,
    super.subscriptionExpiry,
    super.contactEmail,
    super.contactPhone,
    super.address,
    super.billingHistory = const [],
    super.metadata = const {},
    super.classes = const [],
    super.sections = const [],
  });

  factory SchoolModel.fromEntity(SchoolEntity entity) {
    return SchoolModel(
      id: entity.id,
      name: entity.name,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      logoUrl: entity.logoUrl,
      subscriptionPlan: entity.subscriptionPlan,
      subscriptionExpiry: entity.subscriptionExpiry,
      contactEmail: entity.contactEmail,
      contactPhone: entity.contactPhone,
      address: entity.address,
      billingHistory: entity.billingHistory,
      metadata: entity.metadata,
      classes: entity.classes,
      sections: entity.sections,
    );
  }

  factory SchoolModel.fromJson(Map<String, dynamic> json) {
    return SchoolModel(
      id: json['id'] as String,
      name: json['name'] as String,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      logoUrl: json['logoUrl'] as String?,
      subscriptionPlan: SubscriptionPlan.fromString(
        json['subscriptionPlan'] as String?,
      ),
      subscriptionExpiry: json['subscriptionExpiry'] != null
          ? DateTime.parse(json['subscriptionExpiry'] as String)
          : null,
      contactEmail: json['contactEmail'] as String?,
      contactPhone: json['contactPhone'] as String?,
      address: json['address'] as String?,
      billingHistory: (json['billingHistory'] as List<dynamic>? ?? [])
          .map((e) => SchoolPaymentRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? {}),
      classes: (json['classes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      sections: (json['sections'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'isActive': isActive,
    'createdAt': createdAt.toIso8601String(),
    'logoUrl': logoUrl,
    'subscriptionPlan': subscriptionPlan.name,
    'subscriptionExpiry': subscriptionExpiry?.toIso8601String(),
    'contactEmail': contactEmail,
    'contactPhone': contactPhone,
    'address': address,
    'billingHistory': billingHistory.map((e) => e.toJson()).toList(),
    'metadata': metadata,
    'classes': classes,
    'sections': sections,
  };

  factory SchoolModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return SchoolModel(
      id: doc.id,
      name: data['name'] as String? ?? 'Unnamed School',
      isActive: data['isActive'] as bool? ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      logoUrl: data['logoUrl'] as String?,
      subscriptionPlan: SubscriptionPlan.fromString(
        data['subscriptionPlan'] as String?,
      ),
      subscriptionExpiry: (data['subscriptionExpiry'] as Timestamp?)
          ?.toDate(),
      contactEmail: data['contactEmail'] as String?,
      contactPhone: data['contactPhone'] as String?,
      address: data['address'] as String?,
      billingHistory: (data['billingHistory'] as List<dynamic>? ?? [])
          .map((e) => SchoolPaymentRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      metadata: Map<String, dynamic>.from(data['metadata'] as Map? ?? {}),
      classes: (data['classes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      sections: (data['sections'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'isActive': isActive,
    'createdAt': Timestamp.fromDate(createdAt),
    'logoUrl': logoUrl,
    'subscriptionPlan': subscriptionPlan.name,
    'subscriptionExpiry': subscriptionExpiry != null
        ? Timestamp.fromDate(subscriptionExpiry!)
        : null,
    'contactEmail': contactEmail,
    'contactPhone': contactPhone,
    'address': address,
    'billingHistory': billingHistory.map((e) => e.toJson()).toList(),
    'metadata': metadata,
    'classes': classes,
    'sections': sections,
  };
}
