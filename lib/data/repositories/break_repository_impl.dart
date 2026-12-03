import 'package:snabit_task/core/errors/exceptions.dart';
import 'package:snabit_task/core/errors/failures.dart';
import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/data/datasources/local/break_local_datasource.dart';
import 'package:snabit_task/data/models/break_session_model.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/domain/repositories/break_repository.dart';

class BreakRepositoryImpl implements BreakRepository {
  const BreakRepositoryImpl(this._local);

  final BreakLocalDataSource _local;

  @override
  Future<Result<BreakSessionEntity?>> getBreakSession(String userId) async {
    try {
      final cached = await _local.getBreakSession(userId);
      if (cached != null) return Success<BreakSessionEntity?>(cached);
      final now = DateTime.now();
      final session = BreakSessionModel(
        id: 'break_${userId}_${now.millisecondsSinceEpoch}',
        userId: userId,
        startTime: now,
        duration: const Duration(minutes: 20),
        isRunning: true,
      );
      await _local.cacheBreakSession(session);
      return Success<BreakSessionEntity?>(session);
    } on CacheException catch (error) {
      return ResultError<BreakSessionEntity?>(CacheFailure(error.message));
    }
  }

  @override
  Future<Result<BreakSessionEntity>> resetBreak(String userId) async {
    try {
      final current = await _local.getBreakSession(userId);
      final now = DateTime.now();
      final session = BreakSessionModel(
        id: current?.id ?? 'break_${userId}_${now.millisecondsSinceEpoch}',
        userId: userId,
        startTime: now,
        duration: current?.duration ?? const Duration(minutes: 20),
        isRunning: false,
      );
      await _local.cacheBreakSession(session);
      return Success<BreakSessionEntity>(session);
    } on CacheException catch (error) {
      return ResultError<BreakSessionEntity>(CacheFailure(error.message));
    }
  }

  @override
  Future<Result<BreakSessionEntity>> startBreak(String userId) async {
    try {
      final current = await _local.getBreakSession(userId);
      final now = DateTime.now();
      final session = BreakSessionModel(
        id: current?.id ?? 'break_${userId}_${now.millisecondsSinceEpoch}',
        userId: userId,
        startTime: now,
        duration: current?.duration ?? const Duration(minutes: 20),
        isRunning: true,
      );
      await _local.cacheBreakSession(session);
      return Success<BreakSessionEntity>(session);
    } on CacheException catch (error) {
      return ResultError<BreakSessionEntity>(CacheFailure(error.message));
    }
  }

  @override
  Future<Result<BreakSessionEntity>> endBreakEarly({
    required String userId,
    required String breakId,
    required String reason,
  }) async {
    try {
      final current = await _local.getBreakSession(userId);
      if (current == null || current.id != breakId) {
        return const ResultError<BreakSessionEntity>(
          NotFoundFailure('Break session not found.'),
        );
      }
      final updated = BreakSessionModel(
        id: current.id,
        userId: current.userId,
        startTime: current.startTime,
        duration: current.duration,
        isRunning: false,
        endTime: DateTime.now(),
        endedEarly: true,
        earlyEndReason: reason.trim(),
      );
      await _local.cacheBreakSession(updated);
      return Success<BreakSessionEntity>(updated);
    } on CacheException catch (error) {
      return ResultError<BreakSessionEntity>(CacheFailure(error.message));
    }
  }
}
