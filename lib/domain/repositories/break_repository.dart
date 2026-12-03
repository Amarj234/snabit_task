import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/break_session.dart';

abstract interface class BreakRepository {
  Future<Result<BreakSessionEntity?>> getBreakSession(String userId);

  Future<Result<BreakSessionEntity>> resetBreak(String userId);

  Future<Result<BreakSessionEntity>> startBreak(String userId);

  Future<Result<BreakSessionEntity>> endBreakEarly({
    required String userId,
    required String breakId,
    required String reason,
  });
}
