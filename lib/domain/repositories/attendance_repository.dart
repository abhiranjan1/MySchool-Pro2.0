import 'package:edu_connect/domain/entities/attendance_entity.dart';

/// Aggregated attendance statistics for a class on a given date.
class AttendanceStats {
  const AttendanceStats({
    required this.date,
    required this.classId,
    required this.sectionId,
    required this.totalStudents,
    required this.present,
    required this.absent,
    required this.late,
    required this.halfDay,
    required this.excused,
  });

  final DateTime date;
  final String classId;
  final String sectionId;
  final int totalStudents;
  final int present;
  final int absent;
  final int late;
  final int halfDay;
  final int excused;

  double get attendancePercentage =>
      totalStudents == 0 ? 0 : (present + late + halfDay) / totalStudents * 100;
}

/// Contract for attendance marking and reporting.
abstract class AttendanceRepository {
  Future<List<AttendanceEntity>> getAttendanceByDate({
    required String schoolId,
    required String classId,
    required String sectionId,
    required DateTime date,
  });

  Future<void> markAttendance({
    required String schoolId,
    required String classId,
    required String sectionId,
    required DateTime date,
    required List<AttendanceEntity> records,
    required String markedBy,
  });

  Future<List<AttendanceEntity>> getStudentAttendance({
    required String studentId,
    required DateTime startDate,
    required DateTime endDate,
  });

  Future<AttendanceStats> getClassAttendanceStats({
    required String schoolId,
    required String classId,
    required String sectionId,
    required DateTime date,
  });
}
