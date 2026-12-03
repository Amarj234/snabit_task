import 'package:snabit_task/core/errors/exceptions.dart';
import 'package:snabit_task/core/errors/failures.dart';
import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/data/datasources/local/auth_local_datasource.dart';
import 'package:snabit_task/data/models/user_model.dart';
import 'package:snabit_task/domain/entities/user.dart';
import 'package:snabit_task/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._local);

  final AuthLocalDataSource _local;

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    if (password.length < 6) {
      return const ResultError<UserEntity>(
        AuthFailure('Password must be at least 6 characters.'),
      );
    }
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final localPart = normalizedEmail.split('@').first;
      final user = UserModel(
        id: localPart.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_'),
        email: normalizedEmail,
        name: _formatName(localPart),
        token: 'local',
      );
      await _local.cacheCurrentUser(user);
      return Success<UserEntity>(user);
    } on CacheException catch (error) {
      return ResultError<UserEntity>(CacheFailure(error.message));
    }
  }

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    try {
      return Success<UserEntity?>(await _local.getCurrentUser());
    } on CacheException catch (error) {
      return ResultError<UserEntity?>(CacheFailure(error.message));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _local.clearCurrentUser();
      return const Success<void>(null);
    } on CacheException catch (error) {
      return ResultError<void>(CacheFailure(error.message));
    }
  }

  String _formatName(String value) {
    if (value.isEmpty) return 'There';
    final spaced = value.replaceAll(RegExp(r'[._-]+'), ' ').trim();
    return spaced
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
