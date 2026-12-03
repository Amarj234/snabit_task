import 'package:flutter_test/flutter_test.dart';
import 'package:snabit_task/domain/entities/user.dart';
import 'package:snabit_task/domain/usecases/get_current_user.dart';
import 'package:snabit_task/domain/usecases/get_questionnaire.dart';
import 'package:snabit_task/domain/usecases/logout.dart';
import 'package:snabit_task/presentation/app/app_bloc.dart';

import '../../helpers/in_memory_repositories.dart';

void main() {
  const user = UserEntity(
    id: 'amar',
    email: 'amar@example.com',
    name: 'Amar',
    token: 'local',
  );

  group('AppBloc', () {
    test(
      'restores to questionnaire when saved answers are incomplete',
      () async {
        final auth = InMemoryAuthRepository()..currentUser = user;
        final questionnaires = InMemoryQuestionnaireRepository();
        await questionnaires.saveAnswers(
          userId: user.id,
          answers: const <String, String>{'tasks': 'Sweeping'},
          submit: false,
        );
        final bloc = AppBloc(
          getCurrentUser: GetCurrentUserUseCase(auth),
          getQuestionnaire: GetQuestionnaireUseCase(questionnaires),
          logout: LogoutUseCase(auth),
        );
        final restored = bloc.stream.firstWhere(
          (state) => state.status == AppFlowStatus.questionnaire,
        );

        bloc.add(const AppStarted());
        expect((await restored).user, user);
        await bloc.close();
      },
    );

    test('restores to break after a complete questionnaire', () async {
      final auth = InMemoryAuthRepository()..currentUser = user;
      final questionnaires = InMemoryQuestionnaireRepository();
      await questionnaires.saveAnswers(
        userId: user.id,
        answers: const <String, String>{
          'tasks': 'Sweeping',
          'has_phone': 'Yes',
          'used_maps': 'Yes',
          'date_of_birth': '12/05/1990',
        },
        submit: true,
      );
      final bloc = AppBloc(
        getCurrentUser: GetCurrentUserUseCase(auth),
        getQuestionnaire: GetQuestionnaireUseCase(questionnaires),
        logout: LogoutUseCase(auth),
      );
      final restored = bloc.stream.firstWhere(
        (state) => state.status == AppFlowStatus.breakSession,
      );

      bloc.add(const AppStarted());
      expect((await restored).user, user);
      await bloc.close();
    });

    test(
      'sign out clears the local session and preserves questionnaire data',
      () async {
        final auth = InMemoryAuthRepository()..currentUser = user;
        final questionnaires = InMemoryQuestionnaireRepository();
        await questionnaires.saveAnswers(
          userId: user.id,
          answers: const <String, String>{'tasks': 'Sweeping'},
          submit: false,
        );
        final bloc = AppBloc(
          getCurrentUser: GetCurrentUserUseCase(auth),
          getQuestionnaire: GetQuestionnaireUseCase(questionnaires),
          logout: LogoutUseCase(auth),
        );
        final signedOut = bloc.stream.firstWhere(
          (state) => state.status == AppFlowStatus.unauthenticated,
        );

        bloc.add(const AppLoggedOut());
        expect((await signedOut).user, isNull);
        expect(auth.currentUser, isNull);
        expect(
          (await questionnaires.getQuestionnaire(user.id)).valueOrNull?.answers,
          <String, String>{'tasks': 'Sweeping'},
        );
        await bloc.close();
      },
    );
  });
}
