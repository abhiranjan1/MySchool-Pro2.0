import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/leave_request_model.dart';
import 'package:edu_connect/domain/entities/leave_request_entity.dart';
import 'package:edu_connect/domain/repositories/leave_request_repository.dart';

/// Firestore-backed leave request repository with demo-mode fallback.
///
/// Previously this was backed only by an in-memory Riverpod StateNotifier
/// (see the old leave_provider.dart), so every leave request vanished on
/// app restart and was never visible to anyone reviewing it from a
/// different device/session. This repository persists to the `leaves`
/// Firestore collection (already reserved in FirestoreCollections) the
/// same way every other module does.
class LeaveRequestRepositoryImpl implements LeaveRequestRepository {
  LeaveRequestRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily so merely constructing this repository never touches
  // Firebase (mirrors every other *RepositoryImpl in this codebase).
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.leaves);

  // Seeded once from the legacy MockLeaveRequest demo data, then mutated
  // in place for the lifetime of the app when running in demo mode.
  static List<LeaveRequestModel>? _demoSeed;

  List<LeaveRequestModel> get _demoRequests {
    return _demoSeed ??= MockData.leaveRequests
        .map(
          (r) => LeaveRequestModel(
            id: r.id,
            schoolId: MockData.schoolId,
            requesterId: r.requesterId,
            requesterName: r.requesterName,
            requesterRole: r.requesterRole,
            leaveType: r.leaveType,
            startDate: r.startDate,
            endDate: r.endDate,
            reason: r.reason,
            status: LeaveRequestStatus.fromString(r.status),
            createdAt: r.startDate,
          ),
        )
        .toList();
  }

  @override
  Future<List<LeaveRequestEntity>> getLeaveRequests({
    required String schoolId,
  }) async {
    if (_useDemoMode) {
      final results = _demoRequests
          .where((r) => r.schoolId == schoolId)
          .toList()
        ..sort((a, b) => b.startDate.compareTo(a.startDate));
      return results;
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('startDate', descending: true)
        .get();
    return snapshot.docs.map(LeaveRequestModel.fromFirestore).toList();
  }

  @override
  Future<LeaveRequestEntity> submitLeaveRequest(
    LeaveRequestEntity request,
  ) async {
    if (_useDemoMode) {
      final model = LeaveRequestModel.fromEntity(
        request.copyWith(
          id: request.id.isEmpty
              ? 'leave_${DateTime.now().microsecondsSinceEpoch}'
              : request.id,
          createdAt: request.createdAt ?? DateTime.now(),
        ),
      );
      _demoRequests.insert(0, model);
      return model;
    }

    final model = LeaveRequestModel.fromEntity(request);
    final docRef = request.id.isEmpty
        ? _collection.doc()
        : _collection.doc(request.id);
    await docRef.set(model.toFirestore());
    final saved = await docRef.get();
    return LeaveRequestModel.fromFirestore(saved);
  }

  @override
  Future<LeaveRequestEntity> updateStatus({
    required String requestId,
    required LeaveRequestStatus status,
    String? reviewedBy,
    String? reviewerNote,
  }) async {
    if (_useDemoMode) {
      final index = _demoRequests.indexWhere((r) => r.id == requestId);
      if (index == -1) {
        throw StateError('Leave request not found: $requestId');
      }
      final updated = LeaveRequestModel.fromEntity(
        _demoRequests[index].copyWith(
          status: status,
          reviewedBy: reviewedBy,
          reviewedAt: DateTime.now(),
          reviewerNote: reviewerNote,
        ),
      );
      _demoRequests[index] = updated;
      return updated;
    }

    final update = <String, dynamic>{
      'status': status.name,
      'reviewedBy': reviewedBy,
      'reviewedAt': Timestamp.now(),
      if (reviewerNote != null) 'reviewerNote': reviewerNote,
    };
    await _collection.doc(requestId).update(update);
    final doc = await _collection.doc(requestId).get();
    if (!doc.exists) {
      throw StateError('Leave request not found: $requestId');
    }
    return LeaveRequestModel.fromFirestore(doc);
  }

  @override
  Future<void> cancelLeaveRequest(String requestId) async {
    if (_useDemoMode) {
      _demoRequests.removeWhere((r) => r.id == requestId);
      return;
    }
    await _collection.doc(requestId).delete();
  }
}
