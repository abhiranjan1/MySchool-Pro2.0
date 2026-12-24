import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/fee_model.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/domain/repositories/fee_repository.dart';

/// Firestore-backed fee repository with demo-mode fallback.
class FeeRepositoryImpl implements FeeRepository {
  FeeRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.fees);

  @override
  Future<List<FeeEntity>> getFeesByStudent({
    required String studentId,
    required String schoolId,
    String? academicYear,
    FeeStatus? status,
  }) async {
    if (_useDemoMode) {
      var results = MockData.fees
          .where((f) => f.studentId == studentId && f.schoolId == schoolId)
          .toList();
      if (academicYear != null) {
        results = results.where((f) => f.academicYear == academicYear).toList();
      }
      if (status != null) {
        results = results.where((f) => f.status == status).toList();
      }
      return results;
    }

    // `schoolId` must be an equality filter here (not just studentId):
    // the /fees security rule reads resource.data.schoolId, and Firestore
    // rejects a list query with permission-denied unless every field the
    // rule reads from the document is also constrained by the query.
    //
    // No `.orderBy('dueDate')` here, deliberately: adding it back would
    // turn this into a 3-field composite query (schoolId + studentId +
    // dueDate) that doesn't match any deployed index. A per-student fee
    // list is small, so it's sorted client-side below instead of asking
    // for another composite index + index-build wait.
    Query<Map<String, dynamic>> query = _collection
        .where('schoolId', isEqualTo: schoolId)
        .where('studentId', isEqualTo: studentId);

    if (academicYear != null) {
      query = query.where('academicYear', isEqualTo: academicYear);
    }
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    final snapshot = await query.get();
    final results = snapshot.docs.map(FeeModel.fromFirestore).toList();
    results.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return results;
  }

  @override
  Future<FeeEntity?> getFeeById(String feeId) async {
    if (_useDemoMode) {
      try {
        return MockData.fees.firstWhere((f) => f.id == feeId);
      } on StateError {
        return null;
      }
    }

    final doc = await _collection.doc(feeId).get();
    if (!doc.exists) return null;
    return FeeModel.fromFirestore(doc);
  }

  FeeEntity _applyPayment(FeeEntity existing, double amount, String? receiptNumber) {
    final newPaidAmount = existing.paidAmount + amount;
    final newStatus = newPaidAmount >= existing.amount
        ? FeeStatus.paid
        : newPaidAmount > 0
        ? FeeStatus.partial
        : existing.status;

    return existing.copyWith(
      paidAmount: newPaidAmount,
      status: newStatus,
      receiptNumber: receiptNumber ?? existing.receiptNumber,
      paidAt: DateTime.now(),
    );
  }

  @override
  Future<FeeEntity> recordPayment({
    required String feeId,
    required double amount,
    String? receiptNumber,
  }) async {
    if (_useDemoMode) {
      final existing = await getFeeById(feeId);
      if (existing == null) {
        throw StateError('Fee not found: $feeId');
      }
      return updateFee(_applyPayment(existing, amount, receiptNumber));
    }

    // The previous implementation did a plain `getFeeById` read followed by
    // a plain `updateFee` write - two separate round-trips with no
    // atomicity between them. Two taps of "Collect" (easy on a laggy
    // connection, since the button had no in-flight guard either) or two
    // accountants recording a payment on the same fee at the same time can
    // both read the same `paidAmount` before either write lands, both
    // compute the same `newPaidAmount` from the same stale base, and the
    // last write silently clobbers the first's receipt number/paidAt - the
    // fee ledger ends up reflecting only one of the two payments (or, with
    // different interleaving, double-counts a single payment). Wrapping the
    // read + write in a Firestore transaction makes this atomic: the
    // transaction's read always reflects the latest committed value, and a
    // concurrent transaction touching the same document is retried rather
    // than silently losing data.
    final docRef = _collection.doc(feeId);
    return _firestore.runTransaction<FeeEntity>((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw StateError('Fee not found: $feeId');
      }
      final existing = FeeModel.fromFirestore(snapshot);
      final updated = _applyPayment(existing, amount, receiptNumber);
      transaction.update(docRef, FeeModel.fromEntity(updated).toFirestore());
      return updated;
    });
  }

  @override
  Future<List<FeeEntity>> getOverdueFees({
    required String schoolId,
    String? classId,
  }) async {
    if (_useDemoMode) {
      return MockData.fees
          .where(
            (f) =>
                f.schoolId == schoolId &&
                (f.status == FeeStatus.overdue ||
                    (f.status == FeeStatus.pending &&
                        f.dueDate.isBefore(DateTime.now()))),
          )
          .toList();
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .where(
          'status',
          whereIn: [FeeStatus.overdue.name, FeeStatus.pending.name],
        )
        .get();

    final now = DateTime.now();
    return snapshot.docs
        .map(FeeModel.fromFirestore)
        .where((f) => f.dueDate.isBefore(now) && !f.isFullyPaid)
        .toList();
  }

  @override
  Future<FeeEntity> createFee(FeeEntity fee) async {
    if (_useDemoMode) {
      final model = FeeModel.fromEntity(fee);
      MockData.fees.add(model);
      return model;
    }

    final model = FeeModel.fromEntity(fee);
    final docRef = fee.id.isEmpty ? _collection.doc() : _collection.doc(fee.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return FeeModel.fromFirestore(created);
  }

  @override
  Future<FeeEntity> updateFee(FeeEntity fee) async {
    if (_useDemoMode) {
      final index = MockData.fees.indexWhere((f) => f.id == fee.id);
      if (index == -1) throw StateError('Fee not found: ${fee.id}');
      final model = FeeModel.fromEntity(fee);
      MockData.fees[index] = model;
      return model;
    }

    final model = FeeModel.fromEntity(fee);
    await _collection.doc(fee.id).update(model.toFirestore());
    final updated = await _collection.doc(fee.id).get();
    return FeeModel.fromFirestore(updated);
  }
}
