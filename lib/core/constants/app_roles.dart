/// Application user roles with display metadata and dashboard routing helpers.
enum UserRole {
  superAdmin,
  admin,
  principal,
  teacher,
  student,
  parent,
  accountant,
  librarian,
  transportManager;

  /// Human-readable label for UI display.
  String get displayName => switch (this) {
    UserRole.superAdmin => 'Super Admin',
    UserRole.admin => 'Administrator',
    UserRole.principal => 'Principal',
    UserRole.teacher => 'Teacher',
    UserRole.student => 'Student',
    UserRole.parent => 'Parent',
    UserRole.accountant => 'Accountant',
    UserRole.librarian => 'Librarian',
    UserRole.transportManager => 'Transport Manager',
  };

  /// Suggested [Icons] name (Material) for role badges and navigation.
  String get iconName => switch (this) {
    UserRole.superAdmin => 'shield',
    UserRole.admin => 'admin_panel_settings',
    UserRole.principal => 'school',
    UserRole.teacher => 'cast_for_education',
    UserRole.student => 'school_outlined',
    UserRole.parent => 'family_restroom',
    UserRole.accountant => 'account_balance_wallet',
    UserRole.librarian => 'local_library',
    UserRole.transportManager => 'directions_bus',
  };

  /// Base dashboard route for this role.
  String get dashboardRoute => switch (this) {
    UserRole.superAdmin => '/super-admin',
    UserRole.admin || UserRole.principal => '/admin',
    UserRole.teacher => '/teacher',
    UserRole.student => '/student',
    UserRole.parent => '/parent',
    UserRole.accountant => '/accountant',
    UserRole.librarian => '/librarian',
    UserRole.transportManager => '/transport',
  };

  /// Home route after successful authentication.
  String get homeRoute => dashboardRoute;

  /// Parses a role from a Firestore / API string (case-insensitive).
  static UserRole? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase().replaceAll(' ', '');
    for (final role in UserRole.values) {
      if (role.name.toLowerCase() == normalized) return role;
      if (role.displayName.toLowerCase().replaceAll(' ', '') == normalized) {
        return role;
      }
    }
    // Handle camelCase API values like transportManager.
    if (normalized == 'transportmanager') return UserRole.transportManager;
    return null;
  }

  /// Whether this role has school-wide administrative privileges.
  bool get isAdminLevel => this == UserRole.admin || this == UserRole.principal;

  /// Whether this role belongs to teaching staff.
  bool get isTeachingStaff =>
      this == UserRole.teacher || this == UserRole.principal;
}
