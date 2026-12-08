import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/leave_request_entity.dart';

class LeaveRequestModel extends LeaveRequestEntity {
  const LeaveRequestModel({
    required super.id,
    required super.schoolId,
    required super.requesterId,
    required super.requesterName,
    required super.requesterRole,
    required super.leaveType,
    required super.startDate,
    required super.endDate,
    required super.reason,
    super.status = LeaveRequestStatus.pending,
    super.reviewedBy,
    super.reviewedAt,
    super.reviewerNote,
    super.createdAt,
  });

  factory LeaveRequestModel.fromEntity(LeaveRequestEntity entity) {
    return LeaveRequestModel(
      id: entity.id,
      schoolId: entity.schoolId,
      requesterId: entity.requesterId,
      requesterName: entity.requesterName,
      requesterRole: entity.requesterRole,
      leaveType: entity.leaveType,
      startDate: entity.startDate,
      endDate: entity.endDate,
      reason: entity.reason,
      status: entity.status,
      reviewedBy: entity.reviewedBy,
      reviewedAt: entity.reviewedAt,
      reviewerNote: entity.reviewerNote,
      createdAt: entity.createdAt,
    );
  }

  factory LeaveRequestModel.fromJson(Map<String, dynamic> json) {
    return LeaveRequestModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      requesterId: json['requesterId'] as String? ?? '',
      requesterName: json['requesterName'] as String? ?? '',
      requesterRole: json['requesterRole'] as String? ?? '',
      leaveType: json['leaveType'] as String? ?? 'casual',
      startDate: ModelSerialization.parseDateTime(json['startDate']) ??
          DateTime.now(),
      endDate: ModelSerialization.parseDateTime(json['endDate']) ??
          DateTime.now(),
      reason: json['reason'] as String? ?? '',
      status: LeaveRequestStatus.fromString(json['status'] as String?),
      reviewedBy: json['reviewedBy'] as String?,
      reviewedAt: ModelSerialization.parseDateTime(json['reviewedAt']),
      reviewerNote: json['reviewerNote'] as String?,
      createdAt: ModelSerialization.parseDateTime(json['createdAt']),
    );
  }

  factory LeaveRequestModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return LeaveRequestModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'schoolId': schoolId,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'requesterRole': requesterRole,
      'leaveType': leaveType,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'reason': reason,
      'status': status.name,
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt?.toIso8601String(),
      'reviewerNote': reviewerNote,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'requesterId': requesterId,
      'requesterName': requesterName,
      'requesterRole': requesterRole,
      'leaveType': leaveType,
      'startDate': ModelSerialization.toFirestoreDateTime(startDate),
      'endDate': ModelSerialization.toFirestoreDateTime(endDate),
      'reason': reason,
      'status': status.name,
      'reviewedBy': reviewedBy,
      'reviewedAt': ModelSerialization.toFirestoreDateTime(reviewedAt),
      'reviewerNote': reviewerNote,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : ModelSerialization.toFirestoreDateTime(createdAt),
    };
  }

  LeaveRequestEntity toEntity() => this;
}
