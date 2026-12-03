import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/user.dart';
import 'package:snabit_task/domain/repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  const GetCurrentUserUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<UserEntity?>> call() => _repository.getCurrentUser();
}
