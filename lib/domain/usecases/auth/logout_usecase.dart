import 'package:edu_connect/domain/repositories/auth_repository.dart';

/// Signs out the current user and clears the local session.
class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.logout();
}
