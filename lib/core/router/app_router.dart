import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/core/router/role_routes.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/screens/accountant/accountant_dashboard.dart';
import 'package:edu_connect/presentation/screens/admin/admin_dashboard.dart';
import 'package:edu_connect/presentation/screens/admin/admin_shell.dart';
import 'package:edu_connect/presentation/screens/admin/attendance_screen.dart';
import 'package:edu_connect/presentation/screens/admin/fees_screen.dart';
import 'package:edu_connect/presentation/screens/admin/module_placeholder_screen.dart';
import 'package:edu_connect/presentation/screens/admin/notices_screen.dart';
import 'package:edu_connect/presentation/screens/admin/settings_screen.dart';
import 'package:edu_connect/presentation/screens/admin/students_screen.dart';
import 'package:edu_connect/presentation/screens/admin/teachers_screen.dart';
import 'package:edu_connect/presentation/screens/auth/forgot_password_screen.dart';
import 'package:edu_connect/presentation/screens/auth/login_screen.dart';
import 'package:edu_connect/presentation/screens/auth/otp_screen.dart';
import 'package:edu_connect/presentation/screens/auth/splash_screen.dart';
import 'package:edu_connect/presentation/screens/librarian/librarian_dashboard.dart';
import 'package:edu_connect/presentation/screens/parent/parent_dashboard.dart';
import 'package:edu_connect/presentation/screens/parent/parent_shell.dart';
import 'package:edu_connect/presentation/screens/parent/parent_sub_screens.dart';
import 'package:edu_connect/presentation/screens/student/student_dashboard.dart';
import 'package:edu_connect/presentation/screens/student/student_shell.dart';
import 'package:edu_connect/presentation/screens/student/student_sub_screens.dart';
import 'package:edu_connect/presentation/screens/teacher/homework_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/take_attendance_screen.dart';
import 'package:edu_connect/presentation/screens/teacher/teacher_dashboard.dart';
import 'package:edu_connect/presentation/screens/teacher/teacher_extra_screens.dart';
import 'package:edu_connect/presentation/screens/teacher/teacher_shell.dart';
import 'package:edu_connect/presentation/screens/transport/transport_dashboard.dart';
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
        builder: (_, __, child) => AdminShell(child: child),
        routes: [
          GoRoute(path: '/admin', builder: (_, __) => const AdminDashboard()),
          GoRoute(path: '/admin/students', builder: (_, __) => const StudentsScreen()),
          GoRoute(path: '/admin/teachers', builder: (_, __) => const TeachersScreen()),
          GoRoute(path: '/admin/attendance', builder: (_, __) => const AdminAttendanceScreen()),
          GoRoute(path: '/admin/fees', builder: (_, __) => const FeesScreen()),
          GoRoute(path: '/admin/notices', builder: (_, __) => const NoticesScreen()),
          GoRoute(path: '/admin/settings', builder: (_, __) => const SettingsScreen()),
          GoRoute(
            path: '/admin/reports',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Reports',
              description: 'Generate attendance, fee, and academic reports.',
              icon: Icons.assessment,
              metrics: [
                ModuleMetric(label: 'Generated', value: '48', icon: Icons.description),
                ModuleMetric(label: 'Scheduled', value: '6', icon: Icons.schedule),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/exams',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Exams',
              description: 'Manage exam schedules, halls, and invigilation.',
              icon: Icons.quiz,
              metrics: [
                ModuleMetric(label: 'Upcoming', value: '3', icon: Icons.event),
                ModuleMetric(label: 'Classes', value: '12', icon: Icons.class_),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/transport',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Transport',
              description: 'Manage routes, buses, and drivers.',
              icon: Icons.directions_bus,
              metrics: [
                ModuleMetric(label: 'Routes', value: '12', icon: Icons.route),
                ModuleMetric(label: 'Students', value: '486', icon: Icons.people),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/library',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Library',
              description: 'Catalog books and track circulation.',
              icon: Icons.local_library,
              metrics: [
                ModuleMetric(label: 'Books', value: '5,162', icon: Icons.menu_book),
                ModuleMetric(label: 'Issued', value: '342', icon: Icons.book),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/hostel',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Hostel',
              description: 'Room allocation and hostel attendance.',
              icon: Icons.hotel,
              metrics: [
                ModuleMetric(label: 'Rooms', value: '120', icon: Icons.bed),
                ModuleMetric(label: 'Occupancy', value: '94%', icon: Icons.people),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/staff',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Staff',
              description: 'Non-teaching staff records and payroll.',
              icon: Icons.badge,
              metrics: [
                ModuleMetric(label: 'Active', value: '64', icon: Icons.person),
                ModuleMetric(label: 'On leave', value: '3', icon: Icons.beach_access),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/timetable',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Timetable',
              description: 'Build and publish class timetables.',
              icon: Icons.calendar_month,
              metrics: [
                ModuleMetric(label: 'Classes', value: '42', icon: Icons.class_),
                ModuleMetric(label: 'Conflicts', value: '0', icon: Icons.check),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/homework',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Homework',
              description: 'School-wide homework overview and compliance.',
              icon: Icons.assignment,
              metrics: [
                ModuleMetric(label: 'Assigned', value: '128', icon: Icons.assignment),
                ModuleMetric(label: 'Submitted', value: '89%', icon: Icons.upload),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/events',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Events',
              description: 'Plan school events and calendar.',
              icon: Icons.event,
              metrics: [
                ModuleMetric(label: 'This month', value: '5', icon: Icons.event),
                ModuleMetric(label: 'Registrations', value: '312', icon: Icons.how_to_reg),
              ],
            ),
          ),
          GoRoute(
            path: '/admin/analytics',
            builder: (_, __) => const ModulePlaceholderScreen(
              title: 'Analytics',
              description: 'Insights across attendance, fees, and academics.',
              icon: Icons.insights,
              metrics: [
                ModuleMetric(label: 'KPIs tracked', value: '24', icon: Icons.analytics),
                ModuleMetric(label: 'Alerts', value: '2', icon: Icons.notification_important),
              ],
            ),
          ),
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
          GoRoute(path: '/teacher/chat', builder: (_, __) => const TeacherChatScreen()),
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
        ],
      ),
      GoRoute(path: '/accountant', builder: (_, __) => const AccountantDashboard()),
      GoRoute(path: '/librarian', builder: (_, __) => const LibrarianDashboard()),
      GoRoute(path: '/transport', builder: (_, __) => const TransportDashboard()),
    ],
  );
});
