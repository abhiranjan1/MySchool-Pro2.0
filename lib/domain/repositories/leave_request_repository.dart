import 'package:edu_connect/domain/entities/leave_request_entity.dart';

/// Contract for leave requests raised by teachers, staff, and students,
/// and reviewed by an admin/principal.
abstract class LeaveRequestRepository {
  Future<List<LeaveRequestEntity>> getLeaveRequests({
    required String schoolId,
  });

  Future<LeaveRequestEntity> submitLeaveRequest(LeaveRequestEntity request);

  Future<LeaveRequestEntity> updateStatus({
    required String requestId,
    required LeaveRequestStatus status,
    String? reviewedBy,
    String? reviewerNote,
  });

  Future<void> cancelLeaveRequest(String requestId);
}
