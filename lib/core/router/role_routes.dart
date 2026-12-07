import 'package:edu_connect/core/constants/app_roles.dart';

/// Maps [UserRole] to the primary dashboard route segment.
String homeRouteForRole(UserRole role) => switch (role) {
  UserRole.superAdmin => '/super-admin',
  UserRole.admin || UserRole.principal => '/admin',
  UserRole.teacher => '/teacher',
  UserRole.student => '/student',
  UserRole.parent => '/parent',
  UserRole.accountant => '/accountant',
  UserRole.librarian => '/librarian',
  UserRole.transportManager => '/transport',
};

bool isAuthRoute(String location) {
  return location == '/splash' ||
      location == '/login' ||
      location.startsWith('/otp') ||
      location == '/forgot-password';
}
