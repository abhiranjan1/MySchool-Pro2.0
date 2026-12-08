import 'package:edu_connect/domain/entities/leave_request_entity.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Leave-request board shared by every role (teacher, student, staff),
/// backed by [LeaveRequestRepository] - persisted to Firestore the same
/// way every other module in this app is, rather than living only in
/// memory for the current session.
final leaveRequestsProvider =
    AsyncNotifierProvider<LeaveRequestsNotifier, List<LeaveRequestEntity>>(
  LeaveRequestsNotifier.new,
);

class LeaveRequestsNotifier extends AsyncNotifier<List<LeaveRequestEntity>> {
  @override
  Future<List<LeaveRequestEntity>> build() => _fetch();

  Future<List<LeaveRequestEntity>> _fetch() {
    final repo = ref.read(leaveRequestRepositoryProvider);
    return repo.getLeaveRequests(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  Future<void> submit({
    required String requesterId,
    required String requesterName,
    required String requesterRole,
    required String leaveType,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
  }) async {
    final repo = ref.read(leaveRequestRepositoryProvider);
    await repo.submitLeaveRequest(
      LeaveRequestEntity(
        id: '',
        schoolId: ref.read(currentSchoolIdProvider),
        requesterId: requesterId,
        requesterName: requesterName,
        requesterRole: requesterRole,
        leaveType: leaveType,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        createdAt: DateTime.now(),
      ),
    );
    await refresh();
  }

  Future<void> setStatus(
    String id,
    LeaveRequestStatus status, {
    String? reviewedBy,
    String? reviewerNote,
  }) async {
    final repo = ref.read(leaveRequestRepositoryProvider);
    await repo.updateStatus(
      requestId: id,
      status: status,
      reviewedBy: reviewedBy,
      reviewerNote: reviewerNote,
    );
    await refresh();
  }

  Future<void> cancel(String id) async {
    final repo = ref.read(leaveRequestRepositoryProvider);
    await repo.cancelLeaveRequest(id);
    await refresh();
  }
}

/// This requester's own leave requests, most recent first, re-wrapped as
/// an [AsyncValue] so screens get the same loading/error/data states as
/// every other Firestore-backed list in this app.
final myLeaveRequestsProvider =
    Provider.family<AsyncValue<List<LeaveRequestEntity>>, String>(
  (ref, requesterId) {
    final allAsync = ref.watch(leaveRequestsProvider);
    return allAsync.whenData((all) {
      final mine = all.where((r) => r.requesterId == requesterId).toList()
        ..sort((a, b) => b.startDate.compareTo(a.startDate));
      return mine;
    });
  },
);
