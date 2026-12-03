import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/domain/repositories/break_repository.dart';

class EndBreakEarlyUseCase {
  const EndBreakEarlyUseCase(this._repository);

  final BreakRepository _repository;

  Future<Result<BreakSessionEntity>> call({
    required String userId,
    required String breakId,
    required String reason,
  }) => _repository.endBreakEarly(
    userId: userId,
    breakId: breakId,
    reason: reason,
  );
}
