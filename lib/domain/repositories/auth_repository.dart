import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/user.dart';

abstract interface class AuthRepository {
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Result<UserEntity?>> getCurrentUser();

  Future<Result<void>> logout();
}
