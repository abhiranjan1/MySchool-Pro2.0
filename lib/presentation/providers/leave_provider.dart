import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// In-memory leave-request board shared by every role (teacher, student,
/// staff). There's no dedicated backend entity/repository for this yet, so
/// state lives directly on top of [MockData.leaveRequests] - real demo data,
/// just not persisted beyond this session.
final leaveRequestsProvider =
    StateNotifierProvider<LeaveRequestsNotifier, List<MockLeaveRequest>>(
  (ref) => LeaveRequestsNotifier(),
);

class LeaveRequestsNotifier extends StateNotifier<List<MockLeaveRequest>> {
  LeaveRequestsNotifier() : super(List.of(MockData.leaveRequests));

  void submit({
    required String requesterId,
    required String requesterName,
    required String requesterRole,
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) {
    state = [
      MockLeaveRequest(
        id: 'leave_${DateTime.now().microsecondsSinceEpoch}',
        requesterId: requesterId,
        requesterName: requesterName,
        requesterRole: requesterRole,
        leaveType: leaveType,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        status: 'pending',
      ),
      ...state,
    ];
  }

  void setStatus(String id, String status) {
    state = [
      for (final r in state)
        if (r.id == id)
          MockLeaveRequest(
            id: r.id,
            requesterId: r.requesterId,
            requesterName: r.requesterName,
            requesterRole: r.requesterRole,
            leaveType: r.leaveType,
            startDate: r.startDate,
            endDate: r.endDate,
            reason: r.reason,
            status: status,
          )
        else
          r,
    ];
  }

  void cancel(String id) {
    state = state.where((r) => r.id != id).toList();
  }
}

/// This requester's own leave requests, most recent first.
final myLeaveRequestsProvider =
    Provider.family<List<MockLeaveRequest>, String>((ref, requesterId) {
  final all = ref.watch(leaveRequestsProvider);
  final mine = all.where((r) => r.requesterId == requesterId).toList()
    ..sort((a, b) => b.startDate.compareTo(a.startDate));
  return mine;
});
