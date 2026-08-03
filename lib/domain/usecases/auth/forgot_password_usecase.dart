import 'package:edu_connect/domain/repositories/auth_repository.dart';

/// Sends a password reset email to the given address.
class ForgotPasswordUseCase {
  const ForgotPasswordUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) {
    return _repository.forgotPassword(email: email);
  }
}
