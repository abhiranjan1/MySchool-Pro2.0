import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';
import 'package:edu_connect/domain/repositories/attendance_repository.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AttendanceDayState {
  const AttendanceDayState({
    required this.date,
    required this.records,
    required this.stats,
  });

  final DateTime date;
  final List<AttendanceEntity> records;
  final AttendanceStats stats;
}

final attendanceDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

final attendanceProvider =
    AsyncNotifierProvider<AttendanceNotifier, AttendanceDayState>(
  AttendanceNotifier.new,
);

class AttendanceNotifier extends AsyncNotifier<AttendanceDayState> {
  @override
  Future<AttendanceDayState> build() => _load();

  Future<AttendanceDayState> _load() async {
    final repo = ref.read(attendanceRepositoryProvider);
    final date = ref.read(attendanceDateProvider);
    final normalized = DateTime(date.year, date.month, date.day);

    final records = await repo.getAttendanceByDate(
      schoolId: MockData.schoolId,
      classId: MockData.class10Id,
      sectionId: MockData.sectionAId,
      date: normalized,
    );

    final stats = await repo.getClassAttendanceStats(
      schoolId: MockData.schoolId,
      classId: MockData.class10Id,
      sectionId: MockData.sectionAId,
      date: normalized,
    );

    return AttendanceDayState(
      date: normalized,
      records: records,
      stats: stats,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _load());
  }

  Future<void> setDate(DateTime date) async {
    ref.read(attendanceDateProvider.notifier).state = date;
    await refresh();
  }

  /// Persists one day's roster of attendance marks for the current
  /// class/section, then reloads so [attendanceProvider] reflects it.
  Future<void> markAttendance({
    required List<AttendanceEntity> records,
    required String markedBy,
  }) async {
    final repo = ref.read(attendanceRepositoryProvider);
    final date = ref.read(attendanceDateProvider);
    final normalized = DateTime(date.year, date.month, date.day);

    await repo.markAttendance(
      schoolId: MockData.schoolId,
      classId: MockData.class10Id,
      sectionId: MockData.sectionAId,
      date: normalized,
      records: records,
      markedBy: markedBy,
    );
    await refresh();
  }
}

/// One student's attendance history over the last 30 days (used by the
/// student/parent "My Attendance" views, as opposed to [attendanceProvider]
/// which is the teacher-facing whole-class roster for a single date).
final studentAttendanceProvider =
    AsyncNotifierProvider.family<StudentAttendanceNotifier,
        List<AttendanceEntity>, String>(StudentAttendanceNotifier.new);

class StudentAttendanceNotifier
    extends FamilyAsyncNotifier<List<AttendanceEntity>, String> {
  @override
  Future<List<AttendanceEntity>> build(String arg) => _fetch(arg);

  Future<List<AttendanceEntity>> _fetch(String studentId) async {
    final repo = ref.read(attendanceRepositoryProvider);
    final now = DateTime.now();
    final records = await repo.getStudentAttendance(
      studentId: studentId,
      startDate: now.subtract(const Duration(days: 30)),
      endDate: now,
    );
    records.sort((a, b) => b.date.compareTo(a.date));
    return records;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch(arg));
  }
}
