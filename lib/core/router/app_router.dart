import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/core/router/role_routes.dart';
import 'package:edu_connect/domain/entities/school_entity.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/screens/accountant/accountant_dashboard.dart';
// `AccountantDashboard` is defined in both this file and
// accountant_screens.dart; the dashboard import above wins, so the other
// screens are pulled in with that one name hidden to avoid an ambiguous
// import error.
import 'package:edu_connect/presentation/screens/accountant/accountant_screens.dart'
    hide AccountantDashboard;
import 'package:edu_connect/presentation/screens/accountant/accountant_shell.dart';
import 'package:edu_connect/presentation/screens/admin/admin_dashboard.dart';
import 'package:edu_connect/presentation/screens/admin/admin_shell.dart';
import 'package:edu_connect/presentation/screens/admin/admission_screen.dart';
import 'package:edu_connect/presentation/screens/admin/analytics_screen.dart';
import 'package:edu_connect/presentation/screens/admin/attendance_screen.dart';
import 'package:edu_connect/presentation/screens/admin/certificates_screen.dart';
import 'package:edu_connect/presentation/screens/admin/class_section_setup_screen.dart';
import 'package:edu_connect/presentation/screens/admin/events_screen.dart';
import 'package:edu_connect/presentation/screens/admin/exams_screen.dart';
import 'package:edu_connect/presentation/screens/admin/fees_screen.dart';
import 'package:edu_connect/presentation/screens/admin/homework_admin_screen.dart';
import 'package:edu_connect/presentation/screens/admin/hostel_screen.dart';
import 'package:edu_connect/presentation/screens/admin/inventory_screen.dart';
import 'package:edu_connect/presentation/screens/admin/leave_approvals_screen.dart';
import 'package:edu_connect/presentation/screens/admin/library_admin_screen.dart';
import 'package:edu_connect/presentation/screens/admin/notices_screen.dart';
import 'package:edu_connect/presentation/screens/admin/parents_screen.dart';
import 'package:edu_connect/presentation/screens/admin/reports_screen.dart';
import 'package:edu_connect/presentation/screens/admin/settings_screen.dart';
import 'package:edu_connect/presentation/screens/admin/staff_screen.dart';
import 'package:edu_connect/presentation/screens/admin/student_detail_screen.dart';
import 'package:edu_connect/presentation/screens/admin/students_screen.dart';
import 'package:edu_connect/presentation/screens/admin/teachers_screen.dart';
import 'package:edu_connect/presentation/screens/admin/timetable_screen.dart';
import 'package:edu_connect/presentation/screens/admin/transport_admin_screen.dart';
import 'package:edu_connect/presentation/screens/auth/forgot_password_screen.dart';
import 'package:edu_connect/presentation/screens/auth/login_screen.dart';
import 'package:edu_connect/presentation/screens/auth/otp_screen.dart';
import 'package:edu_connect/presentation/screens/auth/splash_screen.dart';
import 'package:edu_connect/presentation/screens/librarian/librarian_dashboard.dart';
// Same ambiguous-name situation as accountant: `LibrarianDashboard` is
// defined in both this file and librarian_screens.dart.
import 'package:edu_connect/presentation/screens/librarian/librarian_screens.dart'
    hide LibrarianDashboard;
import 'package:edu_connect/presentation/screens/librarian/librarian_shell.dart';
import 'package:edu_connect/presentation/screens/parent/parent_dashboard.dart';
import 'package:edu_connect/presentation/screens/parent/parent_shell.dart';
import 'package:edu_connect/presentation/screens/parent/parent_sub_screens.dart';
import 'package:edu_connect/presentation/screens/shared/chat_screens.dart';
import 'package:edu_connect/presentation/screens/student/student_dashboard.dart';
import 'package:edu_connect/presentation/screens/student/student_shell.dart';
import 'package:edu_connect/presentation/screens/student/student_sub_screens.dart';
import 'package:edu_connect/presentation/screens/superadmin/school_form_screen.dart';
import 'package:edu_connect/presentation/screens/superadmin/schools_screen.dart';
import 'package:edu_connect/presentation/screens/superadmin/super_admin_dashboard.dart';
import 'package:edu_connect/presentation/screens/superadmin/super_admin_shell.dart';
import 'package:edu_connect/presentation/screens/teacher/homework_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/leave_request_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/online_class_teacher_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/study_material_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/take_attendance_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/teacher_dashboard.dart';
import 'package:edu_connect/presentation/screens/teacher/teacher_extra_screens.dart';
import 'package:edu_connect/presentation/screens/teacher/teacher_reports_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/teacher_shell.dart';
import 'package:edu_connect/presentation/screens/transport/drivers_screen.dart';
import 'package:edu_connect/presentation/screens/transport/emergency_screen.dart';
import 'package:edu_connect/presentation/screens/transport/fuel_screen.dart';
import 'package:edu_connect/presentation/screens/transport/gps_tracking_screen.dart';
import 'package:edu_connect/presentation/screens/transport/maintenance_screen.dart';
import 'package:edu_connect/presentation/screens/transport/routes_screen.dart';
import 'package:edu_connect/presentation/screens/transport/transport_dashboard.dart';
import 'package:edu_connect/presentation/screens/transport/transport_shell.dart';
import 'package:edu_connect/presentation/screens/transport/vehicles_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Notifies [GoRouter] when auth state changes.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}

bool _canAccessRoute(UserRole role, String location) {
  if (location.startsWith('/super-admin')) {
    return role == UserRole.superAdmin;
  }
  if (location.startsWith('/admin')) {
    return role.isAdminLevel;
  }
  if (location.startsWith('/teacher')) return role == UserRole.teacher;
  if (location.startsWith('/student')) return role == UserRole.student;
  if (location.startsWith('/parent')) return role == UserRole.parent;
  if (location.startsWith('/accountant')) return role == UserRole.accountant;
  if (location.startsWith('/librarian')) return role == UserRole.librarian;
  if (location.startsWith('/transport')) return role == UserRole.transportManager;
  return true;
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;

      if (auth is AuthInitial || auth is AuthLoading) {
        if (location != '/splash') return '/splash';
        return null;
      }

      if (auth is AuthUnauthenticated || auth is AuthError) {
        if (!isAuthRoute(location)) return '/login';
        return null;
      }

      if (auth is AuthAuthenticated) {
        if (isAuthRoute(location) || location == '/splash') {
          return homeRouteForRole(auth.user.role);
        }
        if (!_canAccessRoute(auth.user.role, location)) {
          return homeRouteForRole(auth.user.role);
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: '/otp',
        builder: (_, state) => OtpScreen(
          phone: state.uri.queryParameters['phone'] ?? '',
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        builder: (_, __, child) => SuperAdminShell(child: child),
        routes: [
          GoRoute(
            path: '/super-admin',
            builder: (_, __) => const SuperAdminDashboard(),
          ),
          GoRoute(
            path: '/super-admin/schools',
            builder: (_, __) => const SchoolsScreen(),
          ),
          GoRoute(
            path: '/super-admin/schools/new',
            builder: (_, __) => const SchoolFormScreen(),
          ),
          GoRoute(
            path: '/super-admin/schools/detail',
            builder: (_, state) =>
                SchoolFormScreen(school: state.extra as SchoolEntity?),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => AdminShell(child: child),
        routes: [
          GoRoute(path: '/admin', builder: (_, __) => const AdminDashboard()),
          GoRoute(path: '/admin/students', builder: (_, __) => const StudentsScreen()),
          GoRoute(
            path: '/admin/students/detail',
            builder: (_, state) =>
                StudentDetailScreen(student: state.extra! as StudentEntity),
          ),
          GoRoute(path: '/admin/teachers', builder: (_, __) => const TeachersScreen()),
          GoRoute(path: '/admin/attendance', builder: (_, __) => const AdminAttendanceScreen()),
          GoRoute(path: '/admin/fees', builder: (_, __) => const FeesScreen()),
          GoRoute(path: '/admin/notices', builder: (_, __) => const NoticesScreen()),
          GoRoute(path: '/admin/settings', builder: (_, __) => const SettingsScreen()),
          GoRoute(path: '/admin/reports', builder: (_, __) => const ReportsScreen()),
          GoRoute(path: '/admin/exams', builder: (_, __) => const ExamsScreen()),
          GoRoute(path: '/admin/transport', builder: (_, __) => const TransportAdminScreen()),
          GoRoute(path: '/admin/library', builder: (_, __) => const LibraryAdminScreen()),
          GoRoute(path: '/admin/leave', builder: (_, __) => const AdminLeaveApprovalsScreen()),
          GoRoute(path: '/admin/classes', builder: (_, __) => const ClassSectionSetupScreen()),
          GoRoute(path: '/admin/hostel', builder: (_, __) => const HostelScreen()),
          GoRoute(path: '/admin/staff', builder: (_, __) => const StaffScreen()),
          GoRoute(path: '/admin/timetable', builder: (_, __) => const TimetableScreen()),
          GoRoute(
            path: '/admin/homework',
            builder: (_, __) => const HomeworkAdminScreen(),
          ),
          GoRoute(path: '/admin/events', builder: (_, __) => const EventsScreen()),
          GoRoute(path: '/admin/analytics', builder: (_, __) => const AnalyticsScreen()),
          GoRoute(path: '/admin/admission', builder: (_, __) => const AdmissionScreen()),
          GoRoute(path: '/admin/certificates', builder: (_, __) => const CertificatesScreen()),
          GoRoute(path: '/admin/parents', builder: (_, __) => const ParentsScreen()),
          GoRoute(path: '/admin/inventory', builder: (_, __) => const InventoryScreen()),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => TeacherShell(child: child),
        routes: [
          GoRoute(path: '/teacher', builder: (_, __) => const TeacherDashboard()),
          GoRoute(path: '/teacher/attendance', builder: (_, __) => const TakeAttendanceScreen()),
          GoRoute(path: '/teacher/homework', builder: (_, __) => const TeacherHomeworkScreen()),
          GoRoute(path: '/teacher/marks', builder: (_, __) => const TeacherMarksScreen()),
          GoRoute(path: '/teacher/schedule', builder: (_, __) => const TeacherScheduleScreen()),
          GoRoute(
            path: '/teacher/chat',
            builder: (_, __) => const ChatListScreen(threadRoutePrefix: '/teacher/chat/thread'),
          ),
          GoRoute(
            path: '/teacher/chat/thread',
            builder: (_, state) => ChatThreadScreen(
              roomId: state.uri.queryParameters['roomId'] ?? '',
              title: state.uri.queryParameters['title'],
            ),
          ),
          GoRoute(
            path: '/teacher/leave',
            builder: (_, __) => const TeacherLeaveRequestScreen(),
          ),
          GoRoute(
            path: '/teacher/materials',
            builder: (_, __) => const StudyMaterialScreen(),
          ),
          GoRoute(
            path: '/teacher/online-class',
            builder: (_, __) => const OnlineClassTeacherScreen(),
          ),
          GoRoute(
            path: '/teacher/reports',
            builder: (_, __) => const TeacherReportsScreen(),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => StudentShell(child: child),
        routes: [
          GoRoute(path: '/student', builder: (_, __) => const StudentDashboard()),
          GoRoute(path: '/student/attendance', builder: (_, __) => const StudentAttendanceScreen()),
          GoRoute(path: '/student/homework', builder: (_, __) => const StudentHomeworkScreen()),
          GoRoute(path: '/student/fees', builder: (_, __) => const StudentFeesScreen()),
          GoRoute(path: '/student/results', builder: (_, __) => const StudentResultsScreen()),
          GoRoute(path: '/student/timetable', builder: (_, __) => const StudentTimetableScreen()),
          GoRoute(path: '/student/notices', builder: (_, __) => const StudentNoticesScreen()),
          GoRoute(path: '/student/leave', builder: (_, __) => const StudentLeaveRequestScreen()),
          GoRoute(
            path: '/student/chat',
            builder: (_, __) => const ChatListScreen(threadRoutePrefix: '/student/chat/thread'),
          ),
          GoRoute(
            path: '/student/chat/thread',
            builder: (_, state) => ChatThreadScreen(
              roomId: state.uri.queryParameters['roomId'] ?? '',
              title: state.uri.queryParameters['title'],
            ),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => ParentShell(child: child),
        routes: [
          GoRoute(path: '/parent', builder: (_, __) => const ParentDashboard()),
          GoRoute(path: '/parent/attendance', builder: (_, __) => const ParentAttendanceScreen()),
          GoRoute(path: '/parent/fees', builder: (_, __) => const ParentFeesScreen()),
          GoRoute(path: '/parent/homework', builder: (_, __) => const ParentHomeworkScreen()),
          GoRoute(path: '/parent/results', builder: (_, __) => const ParentResultsScreen()),
          GoRoute(path: '/parent/bus', builder: (_, __) => const ParentBusScreen()),
          GoRoute(
            path: '/parent/chat',
            builder: (_, __) => const ChatListScreen(threadRoutePrefix: '/parent/chat/thread'),
          ),
          GoRoute(
            path: '/parent/chat/thread',
            builder: (_, state) => ChatThreadScreen(
              roomId: state.uri.queryParameters['roomId'] ?? '',
              title: state.uri.queryParameters['title'],
            ),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => AccountantShell(child: child),
        routes: [
          GoRoute(path: '/accountant', builder: (_, __) => const AccountantDashboard()),
          GoRoute(path: '/accountant/collection', builder: (_, __) => const FeeCollectionScreen()),
          GoRoute(path: '/accountant/expenses', builder: (_, __) => const ExpensesScreen()),
          GoRoute(path: '/accountant/income', builder: (_, __) => const IncomeScreen()),
          GoRoute(path: '/accountant/invoices', builder: (_, __) => const InvoicesScreen()),
          GoRoute(path: '/accountant/payroll', builder: (_, __) => const SalaryPayrollScreen()),
          GoRoute(path: '/accountant/gst', builder: (_, __) => const GstReportsScreen()),
          GoRoute(path: '/accountant/export', builder: (_, __) => const ExportScreen()),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => LibrarianShell(child: child),
        routes: [
          GoRoute(path: '/librarian', builder: (_, __) => const LibrarianDashboard()),
          GoRoute(path: '/librarian/books', builder: (_, __) => const BooksScreen()),
          GoRoute(path: '/librarian/issue', builder: (_, __) => const IssueBookScreen()),
          GoRoute(path: '/librarian/return', builder: (_, __) => const ReturnBookScreen()),
          GoRoute(path: '/librarian/fines', builder: (_, __) => const FinesScreen()),
          GoRoute(path: '/librarian/search', builder: (_, __) => const SearchBooksScreen()),
        ],
      ),
      ShellRoute(
        builder: (_, __, child) => TransportShell(child: child),
        routes: [
          GoRoute(path: '/transport', builder: (_, __) => const TransportDashboard()),
          GoRoute(
            path: '/transport/vehicles',
            builder: (_, __) => const VehiclesScreen(),
          ),
          GoRoute(
            path: '/transport/drivers',
            builder: (_, __) => const DriversScreen(),
          ),
          GoRoute(
            path: '/transport/routes',
            builder: (_, __) => const RoutesScreen(),
          ),
          GoRoute(
            path: '/transport/gps',
            builder: (_, __) => const GpsTrackingScreen(),
          ),
          GoRoute(
            path: '/transport/fuel',
            builder: (_, __) => const FuelScreen(),
          ),
          GoRoute(
            path: '/transport/maintenance',
            builder: (_, __) => const MaintenanceScreen(),
          ),
          GoRoute(
            path: '/transport/emergency',
            builder: (_, __) => const EmergencyScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 12),
            Text('No page found for "${state.uri}"'),
            const SizedBox(height: 16),
            FilledButton(
              // '/splash' (not '/', which has no registered route) always
              // redirects to the correct screen for the current auth state.
              onPressed: () => context.go('/splash'),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
