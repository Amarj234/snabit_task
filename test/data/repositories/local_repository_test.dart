import 'package:flutter_test/flutter_test.dart';
import 'package:snabit_task/data/datasources/local/auth_local_datasource.dart';
import 'package:snabit_task/data/datasources/local/break_local_datasource.dart';
import 'package:snabit_task/data/datasources/local/questionnaire_local_datasource.dart';
import 'package:snabit_task/data/models/break_session_model.dart';
import 'package:snabit_task/data/models/questionnaire_model.dart';
import 'package:snabit_task/data/models/user_model.dart';
import 'package:snabit_task/data/repositories/auth_repository_impl.dart';
import 'package:snabit_task/data/repositories/break_repository_impl.dart';
import 'package:snabit_task/data/repositories/questionnaire_repository_impl.dart';

class _MemoryAuthDataSource implements AuthLocalDataSource {
  UserModel? currentUser;

  @override
  Future<void> cacheCurrentUser(UserModel user) async {
    currentUser = user;
  }

  @override
  Future<UserModel?> getCurrentUser() async => currentUser;

  @override
  Future<void> clearCurrentUser() async {
    currentUser = null;
  }
}

class _MemoryQuestionnaireDataSource implements QuestionnaireLocalDataSource {
  final Map<String, QuestionnaireModel> questionnaires =
      <String, QuestionnaireModel>{};

  @override
  Future<QuestionnaireModel?> getQuestionnaire(String userId) async =>
      questionnaires[userId];

  @override
  Future<void> cacheQuestionnaire(QuestionnaireModel questionnaire) async {
    questionnaires[questionnaire.userId] = questionnaire;
  }
}

class _MemoryBreakDataSource implements BreakLocalDataSource {
  final Map<String, BreakSessionModel> sessions = <String, BreakSessionModel>{};

  @override
  Future<BreakSessionModel?> getBreakSession(String userId) async {
    final matching = sessions.values.where(
      (session) => session.userId == userId,
    );
    return matching.isEmpty ? null : matching.first;
  }

  @override
  Future<void> cacheBreakSession(BreakSessionModel session) async {
    sessions[session.id] = session;
  }
}

void main() {
  group('local repositories', () {
    test('saves and restores a local login profile', () async {
      final local = _MemoryAuthDataSource();
      final repository = AuthRepositoryImpl(local);

      final login = await repository.login(
        email: 'Amar@example.com',
        password: 'secret1',
      );
      final restored = await repository.getCurrentUser();

      expect(login.valueOrNull?.email, 'amar@example.com');
      expect(restored.valueOrNull, login.valueOrNull);

      await repository.logout();
      expect((await repository.getCurrentUser()).valueOrNull, isNull);
    });

    test('stores partial questionnaire answers locally', () async {
      final local = _MemoryQuestionnaireDataSource();
      final repository = QuestionnaireRepositoryImpl(local);

      await repository.saveAnswers(
        userId: 'amar',
        answers: const <String, String>{'tasks': 'Sweeping'},
        submit: false,
      );
      final restored = await QuestionnaireRepositoryImpl(local)
          .getQuestionnaire('amar');

      expect(restored.valueOrNull?.answers['tasks'], 'Sweeping');
      expect(restored.valueOrNull?.submittedAt, isNull);
    });

    test(
      'persists a reset timer as stopped until explicitly started',
      () async {
        final local = _MemoryBreakDataSource();
        final repository = BreakRepositoryImpl(local);
        final created = await repository.getBreakSession('amar');
        final reset = await repository.resetBreak('amar');
        final restored = await BreakRepositoryImpl(local)
            .getBreakSession('amar');

        expect(created.valueOrNull?.isRunning, isTrue);
        expect(reset.valueOrNull?.isRunning, isFalse);
        expect(restored.valueOrNull?.isRunning, isFalse);
        expect(
          restored.valueOrNull?.remainingAt(DateTime.now()),
          const Duration(minutes: 20),
        );

        final started = await BreakRepositoryImpl(local).startBreak('amar');
        expect(started.valueOrNull?.isRunning, isTrue);
      },
    );
  });
}
