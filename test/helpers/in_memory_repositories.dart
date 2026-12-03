import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';
import 'package:snabit_task/domain/entities/user.dart';
import 'package:snabit_task/domain/repositories/auth_repository.dart';
import 'package:snabit_task/domain/repositories/break_repository.dart';
import 'package:snabit_task/domain/repositories/questionnaire_repository.dart';

class InMemoryAuthRepository implements AuthRepository {
  UserEntity? currentUser;

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    final user = UserEntity(
      id: email.split('@').first,
      email: email,
      name: email.split('@').first,
      token: 'local',
    );
    currentUser = user;
    return Success<UserEntity>(user);
  }

  @override
  Future<Result<UserEntity?>> getCurrentUser() async =>
      Success<UserEntity?>(currentUser);

  @override
  Future<Result<void>> logout() async {
    currentUser = null;
    return const Success<void>(null);
  }
}

class InMemoryQuestionnaireRepository implements QuestionnaireRepository {
  final Map<String, QuestionnaireEntity> _questionnaires =
      <String, QuestionnaireEntity>{};

  @override
  Future<Result<QuestionnaireEntity>> getQuestionnaire(String userId) async =>
      Success<QuestionnaireEntity>(
        _questionnaires[userId] ?? QuestionnaireEntity(userId: userId),
      );

  @override
  Future<Result<QuestionnaireEntity>> saveAnswers({
    required String userId,
    required Map<String, String> answers,
    required bool submit,
  }) async {
    final saved = QuestionnaireEntity(
      userId: userId,
      answers: Map<String, String>.from(answers),
      submittedAt: submit ? DateTime.now() : null,
    );
    _questionnaires[userId] = saved;
    return Success<QuestionnaireEntity>(saved);
  }
}

class InMemoryBreakRepository implements BreakRepository {
  BreakSessionEntity? session;

  @override
  Future<Result<BreakSessionEntity?>> getBreakSession(String userId) async {
    session ??= BreakSessionEntity(
      id: 'break_$userId',
      userId: userId,
      startTime: DateTime.now(),
      duration: const Duration(minutes: 20),
    );
    return Success<BreakSessionEntity?>(session);
  }

  @override
  Future<Result<BreakSessionEntity>> resetBreak(String userId) async {
    final current = session;
    final now = DateTime.now();
    session = BreakSessionEntity(
      id: current?.id ?? 'break_$userId',
      userId: userId,
      startTime: now,
      duration: current?.duration ?? const Duration(minutes: 20),
      isRunning: false,
    );
    return Success<BreakSessionEntity>(session!);
  }

  @override
  Future<Result<BreakSessionEntity>> startBreak(String userId) async {
    final current = session;
    final now = DateTime.now();
    session = BreakSessionEntity(
      id: current?.id ?? 'break_$userId',
      userId: userId,
      startTime: now,
      duration: current?.duration ?? const Duration(minutes: 20),
      isRunning: true,
    );
    return Success<BreakSessionEntity>(session!);
  }

  @override
  Future<Result<BreakSessionEntity>> endBreakEarly({
    required String userId,
    required String breakId,
    required String reason,
  }) async {
    final current = session;
    if (current == null || current.id != breakId) {
      throw StateError('Break session not found');
    }
    session = BreakSessionEntity(
      id: current.id,
      userId: current.userId,
      startTime: current.startTime,
      duration: current.duration,
      isRunning: false,
      endTime: DateTime.now(),
      endedEarly: true,
      earlyEndReason: reason,
    );
    return Success<BreakSessionEntity>(session!);
  }
}
