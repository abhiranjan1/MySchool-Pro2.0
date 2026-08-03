import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/domain/entities/user_entity.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Authentication lifecycle states.
sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final UserEntity user;
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  const AuthError(this.message);
  final String message;
}

/// Demo credential catalog for development and QA.
abstract final class DemoCredentials {
  static const adminEmail = 'admin@educonnect.demo';
  static const adminPassword = 'admin123';

  static const teacherEmail = 'teacher@educonnect.demo';
  static const teacherPassword = 'teacher123';

  static const studentEmail = 'student@educonnect.demo';
  static const studentPassword = 'student123';

  static const parentEmail = 'parent@educonnect.demo';
  static const parentPassword = 'parent123';

  static const accountantEmail = 'accountant@educonnect.demo';
  static const accountantPassword = 'accountant123';

  static const librarianEmail = 'librarian@educonnect.demo';
  static const librarianPassword = 'librarian123';

  static const transportEmail = 'transport@educonnect.demo';
  static const transportPassword = 'transport123';

  static const principalEmail = 'principal@educonnect.demo';
  static const principalPassword = 'principal123';

  static const Map<String, ({String password, UserEntity user})> _accounts = {
    adminEmail: (
      password: adminPassword,
      user: UserEntity(
        id: 'demo-admin',
        email: adminEmail,
        displayName: 'Aarav Sharma',
        role: UserRole.admin,
        schoolName: 'Green Valley International School',
      ),
    ),
    principalEmail: (
      password: principalPassword,
      user: UserEntity(
        id: 'demo-principal',
        email: principalEmail,
        displayName: 'Dr. Meera Iyer',
        role: UserRole.principal,
        schoolName: 'Green Valley International School',
      ),
    ),
    teacherEmail: (
      password: teacherPassword,
      user: UserEntity(
        id: 'demo-teacher',
        email: teacherEmail,
        displayName: 'Priya Nair',
        role: UserRole.teacher,
        schoolName: 'Green Valley International School',
      ),
    ),
    studentEmail: (
      password: studentPassword,
      user: UserEntity(
        id: 'demo-student',
        email: studentEmail,
        displayName: 'Rohan Mehta',
        role: UserRole.student,
        schoolName: 'Green Valley International School',
      ),
    ),
    parentEmail: (
      password: parentPassword,
      user: UserEntity(
        id: 'demo-parent',
        email: parentEmail,
        displayName: 'Sunita Mehta',
        role: UserRole.parent,
        schoolName: 'Green Valley International School',
      ),
    ),
    accountantEmail: (
      password: accountantPassword,
      user: UserEntity(
        id: 'demo-accountant',
        email: accountantEmail,
        displayName: 'Vikram Singh',
        role: UserRole.accountant,
        schoolName: 'Green Valley International School',
      ),
    ),
    librarianEmail: (
      password: librarianPassword,
      user: UserEntity(
        id: 'demo-librarian',
        email: librarianEmail,
        displayName: 'Anita Desai',
        role: UserRole.librarian,
        schoolName: 'Green Valley International School',
      ),
    ),
    transportEmail: (
      password: transportPassword,
      user: UserEntity(
        id: 'demo-transport',
        email: transportEmail,
        displayName: 'Rajesh Kumar',
        role: UserRole.transportManager,
        schoolName: 'Green Valley International School',
      ),
    ),
  };

  static UserEntity? userForRole(UserRole role) {
    for (final entry in _accounts.entries) {
      if (entry.value.user.role == role) return entry.value.user;
    }
    return null;
  }

  static UserEntity? authenticate(String email, String password) {
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) return null;
    return account.user;
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthInitial());

  UserEntity? get currentUser {
    final current = state;
    return current is AuthAuthenticated ? current.user : null;
  }

  Future<void> checkSession() async {
    state = const AuthLoading();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    state = const AuthUnauthenticated();
  }

  Future<void> loginEmail(String email, String password) async {
    state = const AuthLoading();
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final user = DemoCredentials.authenticate(email, password);
    if (user != null) {
      state = AuthAuthenticated(user);
      return;
    }

    state = const AuthError('Invalid email or password. Try demo credentials.');
  }

  Future<void> loginDemo(UserRole role) async {
    state = const AuthLoading();
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final user = DemoCredentials.userForRole(role);
    if (user != null) {
      state = AuthAuthenticated(user);
      return;
    }

    state = const AuthError('Demo account not available for this role.');
  }

  Future<void> verifyOtp(String phone, String otp) async {
    state = const AuthLoading();
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (otp.length == 6) {
      state = AuthAuthenticated(
        UserEntity(
          id: 'otp-user',
          email: '$phone@otp.demo',
          displayName: 'OTP User',
          role: UserRole.parent,
          phone: phone,
          schoolName: 'Green Valley International School',
        ),
      );
      return;
    }

    state = const AuthError('Invalid OTP. Please try again.');
  }

  Future<void> forgotPassword(String email) async {
    state = const AuthLoading();
    await Future<void>.delayed(const Duration(milliseconds: 800));
    state = const AuthUnauthenticated();
  }

  void logout() {
    state = const AuthUnauthenticated();
  }

  void clearError() {
    if (state is AuthError) {
      state = const AuthUnauthenticated();
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  final auth = ref.watch(authProvider);
  return auth is AuthAuthenticated ? auth.user : null;
});
