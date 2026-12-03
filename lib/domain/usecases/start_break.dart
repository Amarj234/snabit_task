import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/domain/repositories/break_repository.dart';

class StartBreakUseCase {
  const StartBreakUseCase(this._repository);

  final BreakRepository _repository;

  Future<Result<BreakSessionEntity>> call(String userId) =>
      _repository.startBreak(userId);
}
