import 'package:get_it/get_it.dart';
import 'package:snabit_task/data/datasources/local/app_database.dart';
import 'package:snabit_task/data/datasources/local/auth_local_datasource.dart';
import 'package:snabit_task/data/datasources/local/break_local_datasource.dart';
import 'package:snabit_task/data/datasources/local/questionnaire_local_datasource.dart';
import 'package:snabit_task/data/repositories/auth_repository_impl.dart';
import 'package:snabit_task/data/repositories/break_repository_impl.dart';
import 'package:snabit_task/data/repositories/questionnaire_repository_impl.dart';
import 'package:snabit_task/domain/repositories/auth_repository.dart';
import 'package:snabit_task/domain/repositories/break_repository.dart';
import 'package:snabit_task/domain/repositories/questionnaire_repository.dart';
import 'package:snabit_task/domain/usecases/end_break_early.dart';
import 'package:snabit_task/domain/usecases/get_break_session.dart';
import 'package:snabit_task/domain/usecases/get_current_user.dart';
import 'package:snabit_task/domain/usecases/get_questionnaire.dart';
import 'package:snabit_task/domain/usecases/login.dart';
import 'package:snabit_task/domain/usecases/logout.dart';
import 'package:snabit_task/domain/usecases/reset_break.dart';
import 'package:snabit_task/domain/usecases/save_questionnaire.dart';
import 'package:snabit_task/domain/usecases/start_break.dart';
import 'package:snabit_task/presentation/app/app_bloc.dart';
import 'package:snabit_task/presentation/break_session/break_bloc.dart';
import 'package:snabit_task/presentation/login/login_bloc.dart';
import 'package:snabit_task/presentation/questionnaire/questionnaire_bloc.dart';

final GetIt di = GetIt.instance;

Future<void> configureDependencies() async {
  if (di.isRegistered<AppDatabase>()) return;

  di.registerLazySingleton<AppDatabase>(() => AppDatabase.instance);
  di.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSource(di<AppDatabase>()),
  );
  di.registerLazySingleton<QuestionnaireLocalDataSource>(
    () => QuestionnaireLocalDataSource(di<AppDatabase>()),
  );
  di.registerLazySingleton<BreakLocalDataSource>(
    () => BreakLocalDataSource(di<AppDatabase>()),
  );

  di.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(di<AuthLocalDataSource>()),
  );
  di.registerLazySingleton<QuestionnaireRepository>(
    () => QuestionnaireRepositoryImpl(di<QuestionnaireLocalDataSource>()),
  );
  di.registerLazySingleton<BreakRepository>(
    () => BreakRepositoryImpl(di<BreakLocalDataSource>()),
  );

  di.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(di<AuthRepository>()),
  );
  di.registerLazySingleton<GetCurrentUserUseCase>(
    () => GetCurrentUserUseCase(di<AuthRepository>()),
  );
  di.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(di<AuthRepository>()),
  );
  di.registerLazySingleton<GetQuestionnaireUseCase>(
    () => GetQuestionnaireUseCase(di<QuestionnaireRepository>()),
  );
  di.registerLazySingleton<SaveQuestionnaireUseCase>(
    () => SaveQuestionnaireUseCase(di<QuestionnaireRepository>()),
  );
  di.registerLazySingleton<GetBreakSessionUseCase>(
    () => GetBreakSessionUseCase(di<BreakRepository>()),
  );
  di.registerLazySingleton<EndBreakEarlyUseCase>(
    () => EndBreakEarlyUseCase(di<BreakRepository>()),
  );
  di.registerLazySingleton<ResetBreakUseCase>(
    () => ResetBreakUseCase(di<BreakRepository>()),
  );
  di.registerLazySingleton<StartBreakUseCase>(
    () => StartBreakUseCase(di<BreakRepository>()),
  );

  di.registerFactory<AppBloc>(
    () => AppBloc(
      getCurrentUser: di<GetCurrentUserUseCase>(),
      getQuestionnaire: di<GetQuestionnaireUseCase>(),
      logout: di<LogoutUseCase>(),
    ),
  );
  di.registerFactory<LoginBloc>(() => LoginBloc(login: di<LoginUseCase>()));
  di.registerFactory<QuestionnaireBloc>(
    () => QuestionnaireBloc(
      getQuestionnaire: di<GetQuestionnaireUseCase>(),
      saveQuestionnaire: di<SaveQuestionnaireUseCase>(),
    ),
  );
  di.registerFactory<BreakBloc>(
    () => BreakBloc(
      getBreakSession: di<GetBreakSessionUseCase>(),
      endBreakEarly: di<EndBreakEarlyUseCase>(),
      resetBreak: di<ResetBreakUseCase>(),
      startBreak: di<StartBreakUseCase>(),
    ),
  );
}
