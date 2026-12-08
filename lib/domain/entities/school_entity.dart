/// A single customer (tenant) school on the EduConnect SaaS platform.
///
/// Every other entity in the app (students, teachers, fees, ...) already
/// carries a `schoolId` field that scopes it to one of these. This entity is
/// the tenant record itself: who owns it, whether their subscription is
/// active, and what plan/billing history applies — managed exclusively from
/// the Super Admin panel.
library;

enum SubscriptionPlan {
  trial,
  basic,
  pro,
  enterprise;

  String get displayName => switch (this) {
    SubscriptionPlan.trial => 'Trial',
    SubscriptionPlan.basic => 'Basic',
    SubscriptionPlan.pro => 'Pro',
    SubscriptionPlan.enterprise => 'Enterprise',
  };

  static SubscriptionPlan fromString(String? value) {
    if (value == null) return SubscriptionPlan.trial;
    return SubscriptionPlan.values.firstWhere(
      (p) => p.name.toLowerCase() == value.toLowerCase(),
      orElse: () => SubscriptionPlan.trial,
    );
  }
}

/// One payment/billing entry recorded against a school by the Super Admin.
class SchoolPaymentRecord {
  const SchoolPaymentRecord({
    required this.id,
    required this.amount,
    required this.currency,
    required this.paidAt,
    required this.plan,
    this.note,
    this.recordedBy,
  });

  final String id;
  final double amount;
  final String currency;
  final DateTime paidAt;
  final SubscriptionPlan plan;
  final String? note;
  final String? recordedBy;

  Map<String, dynamic> toJson() => {
    'id': id,
    'amount': amount,
    'currency': currency,
    'paidAt': paidAt.toIso8601String(),
    'plan': plan.name,
    'note': note,
    'recordedBy': recordedBy,
  };

  factory SchoolPaymentRecord.fromJson(Map<String, dynamic> json) {
    return SchoolPaymentRecord(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'INR',
      paidAt: DateTime.parse(json['paidAt'] as String),
      plan: SubscriptionPlan.fromString(json['plan'] as String?),
      note: json['note'] as String?,
      recordedBy: json['recordedBy'] as String?,
    );
  }
}

class SchoolEntity {
  const SchoolEntity({
    required this.id,
    required this.name,
    required this.isActive,
    required this.createdAt,
    this.logoUrl,
    this.subscriptionPlan = SubscriptionPlan.trial,
    this.subscriptionExpiry,
    this.contactEmail,
    this.contactPhone,
    this.address,
    this.billingHistory = const [],
    this.metadata = const {},
    this.classes = const [],
    this.sections = const [],
  });

  final String id;
  final String name;
  final bool isActive;
  final DateTime createdAt;
  final String? logoUrl;
  final SubscriptionPlan subscriptionPlan;
  final DateTime? subscriptionExpiry;
  final String? contactEmail;
  final String? contactPhone;
  final String? address;
  final List<SchoolPaymentRecord> billingHistory;
  final Map<String, dynamic> metadata;

  /// This school's own class names (e.g. 'Nursery', '1', '2', ... '12'),
  /// in display order. Previously every admission form hardcoded a fixed
  /// subset (['Nursery', '1', '6', '9', '11']) with no way for a school to
  /// add its own classes — this is the per-tenant master data for that.
  final List<String> classes;

  /// This school's own section names (e.g. 'A', 'B', 'C'), shared across
  /// all classes. Same rationale as [classes].
  final List<String> sections;

  bool get isExpired =>
      subscriptionExpiry != null &&
      subscriptionExpiry!.isBefore(DateTime.now());

  /// What actually gates access: deactivated OR subscription lapsed.
  bool get isAccessible => isActive && !isExpired;

  bool get isExpiringSoon {
    if (subscriptionExpiry == null) return false;
    final daysLeft = subscriptionExpiry!.difference(DateTime.now()).inDays;
    return daysLeft >= 0 && daysLeft <= 7;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  SchoolEntity copyWith({
    String? id,
    String? name,
    bool? isActive,
    DateTime? createdAt,
    String? logoUrl,
    SubscriptionPlan? subscriptionPlan,
    DateTime? subscriptionExpiry,
    String? contactEmail,
    String? contactPhone,
    String? address,
    List<SchoolPaymentRecord>? billingHistory,
    Map<String, dynamic>? metadata,
    List<String>? classes,
    List<String>? sections,
  }) {
    return SchoolEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      logoUrl: logoUrl ?? this.logoUrl,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionExpiry: subscriptionExpiry ?? this.subscriptionExpiry,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      address: address ?? this.address,
      billingHistory: billingHistory ?? this.billingHistory,
      metadata: metadata ?? this.metadata,
      classes: classes ?? this.classes,
      sections: sections ?? this.sections,
    );
  }
}
