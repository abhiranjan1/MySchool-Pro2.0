import 'package:edu_connect/domain/entities/user_entity.dart';
import 'package:edu_connect/domain/repositories/auth_repository.dart';

/// Signs in a user with email and password.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<UserEntity> call({
    required String email,
    required String password,
  }) {
    return _repository.loginEmail(email: email, password: password);
  }
}
