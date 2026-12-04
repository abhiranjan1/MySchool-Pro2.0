import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/attendance_model.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/repositories/attendance_repository.dart';

/// Firestore-backed attendance repository with demo-mode fallback.
class AttendanceRepositoryImpl implements AttendanceRepository {
  AttendanceRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.attendance);

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Future<List<AttendanceEntity>> getAttendanceByDate({
    required String schoolId,
    required String classId,
    required String sectionId,
    required DateTime date,
  }) async {
    if (_useDemoMode) {
      return MockData.attendanceForDate(date)
          .where(
            (a) =>
                a.schoolId == schoolId &&
                a.classId == classId &&
                a.sectionId == sectionId,
          )
          .toList();
    }

    final normalized = DateTime(date.year, date.month, date.day);
    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .where('classId', isEqualTo: classId)
        .where('sectionId', isEqualTo: sectionId)
        .where('date', isEqualTo: Timestamp.fromDate(normalized))
        .get();

    return snapshot.docs.map(AttendanceModel.fromFirestore).toList();
  }

  @override
  Future<void> markAttendance({
    required String schoolId,
    required String classId,
    required String sectionId,
    required DateTime date,
    required List<AttendanceEntity> records,
    required String markedBy,
  }) async {
    if (_useDemoMode) {
      return;
    }

    final batch = _firestore.batch();
    final dateKey = _dateKey(date);

    for (final record in records) {
      final model = AttendanceModel.fromEntity(record);
      final docId = record.id.isNotEmpty
          ? record.id
          : '${schoolId}_${classId}_${sectionId}_${dateKey}_${record.studentId}';
      final docRef = _collection.doc(docId);
      batch.set(docRef, {...model.toFirestore(), 'markedBy': markedBy});
    }

    await batch.commit();
  }

  @override
  Future<List<AttendanceEntity>> getStudentAttendance({
    required String studentId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (_useDemoMode) {
      final days = endDate.difference(startDate).inDays + 1;
      final records = <AttendanceEntity>[];
      for (var i = 0; i < days; i++) {
        final date = startDate.add(Duration(days: i));
        final dayRecords = MockData.attendanceForDate(
          date,
        ).where((a) => a.studentId == studentId);
        records.addAll(dayRecords);
      }
      return records;
    }

    final snapshot = await _collection
        .where('studentId', isEqualTo: studentId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('date')
        .get();

    return snapshot.docs.map(AttendanceModel.fromFirestore).toList();
  }

  @override
  Future<AttendanceStats> getClassAttendanceStats({
    required String schoolId,
    required String classId,
    required String sectionId,
    required DateTime date,
  }) async {
    final records = await getAttendanceByDate(
      schoolId: schoolId,
      classId: classId,
      sectionId: sectionId,
      date: date,
    );

    return AttendanceStats(
      date: date,
      classId: classId,
      sectionId: sectionId,
      totalStudents: records.length,
      present: records
          .where((r) => r.status == AttendanceStatus.present)
          .length,
      absent: records.where((r) => r.status == AttendanceStatus.absent).length,
      late: records.where((r) => r.status == AttendanceStatus.late).length,
      halfDay: records
          .where((r) => r.status == AttendanceStatus.halfDay)
          .length,
      excused: records
          .where((r) => r.status == AttendanceStatus.excused)
          .length,
    );
  }
}
