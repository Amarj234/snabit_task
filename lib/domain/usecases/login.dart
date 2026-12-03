import 'package:snabit_task/core/errors/failures.dart';
import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/user.dart';
import 'package:snabit_task/domain/repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity>> call({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(normalizedEmail)) {
      return const ResultError(
        ValidationFailure('Enter a valid email address.'),
      );
    }
    if (password.length < 6) {
      return const ResultError(
        ValidationFailure('Password must be at least 6 characters.'),
      );
    }
    return _repository.login(email: normalizedEmail, password: password);
  }
}
