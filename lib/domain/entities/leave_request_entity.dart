/// Leave request submitted by a teacher, staff member, or student and
/// reviewed by an admin/principal.
enum LeaveRequestStatus {
  pending,
  approved,
  rejected;

  static LeaveRequestStatus fromString(String? value) {
    if (value == null || value.isEmpty) return LeaveRequestStatus.pending;
    final normalized = value.trim().toLowerCase();
    for (final status in LeaveRequestStatus.values) {
      if (status.name.toLowerCase() == normalized) return status;
    }
    return LeaveRequestStatus.pending;
  }
}

class LeaveRequestEntity {
  const LeaveRequestEntity({
    required this.id,
    required this.schoolId,
    required this.requesterId,
    required this.requesterName,
    required this.requesterRole,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.status = LeaveRequestStatus.pending,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewerNote,
    this.createdAt,
  });

  final String id;
  final String schoolId;
  final String requesterId;
  final String requesterName;
  final String requesterRole;
  final String leaveType;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final LeaveRequestStatus status;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewerNote;
  final DateTime? createdAt;

  LeaveRequestEntity copyWith({
    String? id,
    String? schoolId,
    String? requesterId,
    String? requesterName,
    String? requesterRole,
    String? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    LeaveRequestStatus? status,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? reviewerNote,
    DateTime? createdAt,
  }) {
    return LeaveRequestEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      requesterId: requesterId ?? this.requesterId,
      requesterName: requesterName ?? this.requesterName,
      requesterRole: requesterRole ?? this.requesterRole,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewerNote: reviewerNote ?? this.reviewerNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
