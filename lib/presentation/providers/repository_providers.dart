import 'package:edu_connect/data/datasources/local/auth_local_datasource.dart';
import 'package:edu_connect/data/datasources/local/hive_service.dart';
import 'package:edu_connect/data/datasources/remote/auth_remote_datasource.dart';
import 'package:edu_connect/data/repositories/attendance_repository_impl.dart';
import 'package:edu_connect/data/repositories/auth_repository_impl.dart';
import 'package:edu_connect/data/repositories/certificate_repository_impl.dart';
import 'package:edu_connect/data/repositories/chat_repository_impl.dart';
import 'package:edu_connect/data/repositories/event_repository_impl.dart';
import 'package:edu_connect/data/repositories/expense_repository_impl.dart';
import 'package:edu_connect/data/repositories/exam_repository_impl.dart';
import 'package:edu_connect/data/repositories/exam_result_repository_impl.dart';
import 'package:edu_connect/data/repositories/fee_repository_impl.dart';
import 'package:edu_connect/data/repositories/homework_repository_impl.dart';
import 'package:edu_connect/data/repositories/hostel_repository_impl.dart';
import 'package:edu_connect/data/repositories/inventory_repository_impl.dart';
import 'package:edu_connect/data/repositories/leave_request_repository_impl.dart';
import 'package:edu_connect/data/repositories/library_repository_impl.dart';
import 'package:edu_connect/data/repositories/notice_repository_impl.dart';
import 'package:edu_connect/data/repositories/online_class_repository_impl.dart';
import 'package:edu_connect/data/repositories/parent_repository_impl.dart';
import 'package:edu_connect/data/repositories/school_repository_impl.dart';
import 'package:edu_connect/data/repositories/staff_repository_impl.dart';
import 'package:edu_connect/data/repositories/student_repository_impl.dart';
import 'package:edu_connect/data/repositories/study_material_repository_impl.dart';
import 'package:edu_connect/data/repositories/teacher_repository_impl.dart';
import 'package:edu_connect/data/repositories/timetable_repository_impl.dart';
import 'package:edu_connect/data/repositories/transport_repository_impl.dart';
import 'package:edu_connect/domain/repositories/attendance_repository.dart';
import 'package:edu_connect/domain/repositories/auth_repository.dart';
import 'package:edu_connect/domain/repositories/certificate_repository.dart';
import 'package:edu_connect/domain/repositories/chat_repository.dart';
import 'package:edu_connect/domain/repositories/event_repository.dart';
import 'package:edu_connect/domain/repositories/expense_repository.dart';
import 'package:edu_connect/domain/repositories/exam_repository.dart';
import 'package:edu_connect/domain/repositories/exam_result_repository.dart';
import 'package:edu_connect/domain/repositories/fee_repository.dart';
import 'package:edu_connect/domain/repositories/homework_repository.dart';
import 'package:edu_connect/domain/repositories/hostel_repository.dart';
import 'package:edu_connect/domain/repositories/inventory_repository.dart';
import 'package:edu_connect/domain/repositories/leave_request_repository.dart';
import 'package:edu_connect/domain/repositories/library_repository.dart';
import 'package:edu_connect/domain/repositories/notice_repository.dart';
import 'package:edu_connect/domain/repositories/online_class_repository.dart';
import 'package:edu_connect/domain/repositories/parent_repository.dart';
import 'package:edu_connect/domain/repositories/school_repository.dart';
import 'package:edu_connect/domain/repositories/staff_repository.dart';
import 'package:edu_connect/domain/repositories/student_repository.dart';
import 'package:edu_connect/domain/repositories/study_material_repository.dart';
import 'package:edu_connect/domain/repositories/teacher_repository.dart';
import 'package:edu_connect/domain/repositories/timetable_repository.dart';
import 'package:edu_connect/domain/repositories/transport_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Per-instance override for every repository's demo-mode flag, read by
/// every repository provider below instead of each one silently falling
/// back to the compile-time [AppConstants.useDemoMode] constant.
///
/// Before this provider existed, every repository impl below was
/// constructed with no arguments at all (e.g. `StudentRepositoryImpl()`),
/// even though every one of them already supports a `useDemoMode`
/// constructor parameter for exactly this purpose (the same pattern
/// `AuthRepositoryImpl` uses for its own `_useDemoMode` field). That meant
/// the per-instance override capability was dead code everywhere except
/// `AuthRepositoryImpl` itself: there was no way to flip any repository to
/// demo mode via Riverpod (e.g. from a test, or a future "preview demo
/// data" feature) without also being able to edit the global constant,
/// defeating the whole point of a per-instance override. Left at its
/// default (`null`), every repository behaves exactly as before: it falls
/// through to `AppConstants.useDemoMode`.
final useDemoModeOverrideProvider = Provider<bool?>((ref) => null);

final hiveServiceProvider = Provider<HiveService>((ref) {
  return HiveService.instance;
});

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  final hive = ref.watch(hiveServiceProvider);
  return AuthLocalDataSourceImpl(userBox: hive.userBox);
});

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return FirebaseAuthRemoteDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repo = AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

final studentRepositoryProvider = Provider<StudentRepository>((ref) {
  return StudentRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final schoolRepositoryProvider = Provider<SchoolRepository>((ref) {
  return SchoolRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final teacherRepositoryProvider = Provider<TeacherRepository>((ref) {
  return TeacherRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  return AttendanceRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final feeRepositoryProvider = Provider<FeeRepository>((ref) {
  return FeeRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final homeworkRepositoryProvider = Provider<HomeworkRepository>((ref) {
  return HomeworkRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return NoticeRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return ExamRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final examResultRepositoryProvider = Provider<ExamResultRepository>((ref) {
  return ExamResultRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return LibraryRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final transportRepositoryProvider = Provider<TransportRepository>((ref) {
  return TransportRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final hostelRepositoryProvider = Provider<HostelRepository>((ref) {
  return HostelRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return InventoryRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final staffRepositoryProvider = Provider<StaffRepository>((ref) {
  return StaffRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final certificateRepositoryProvider = Provider<CertificateRepository>((ref) {
  return CertificateRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final timetableRepositoryProvider = Provider<TimetableRepository>((ref) {
  return TimetableRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final parentRepositoryProvider = Provider<ParentRepository>((ref) {
  return ParentRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final studyMaterialRepositoryProvider = Provider<StudyMaterialRepository>((
  ref,
) {
  return StudyMaterialRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final onlineClassRepositoryProvider = Provider<OnlineClassRepository>((ref) {
  return OnlineClassRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});

final leaveRequestRepositoryProvider = Provider<LeaveRequestRepository>((ref) {
  return LeaveRequestRepositoryImpl(
    useDemoMode: ref.watch(useDemoModeOverrideProvider),
  );
});
