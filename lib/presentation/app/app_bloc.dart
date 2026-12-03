import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snabit_task/domain/entities/user.dart';
import 'package:snabit_task/domain/usecases/get_current_user.dart';
import 'package:snabit_task/domain/usecases/get_questionnaire.dart';
import 'package:snabit_task/domain/usecases/logout.dart';

enum AppFlowStatus { unknown, unauthenticated, questionnaire, breakSession }

class AppState extends Equatable {
  const AppState({
    this.status = AppFlowStatus.unknown,
    this.user,
    this.errorMessage,
  });

  final AppFlowStatus status;
  final UserEntity? user;
  final String? errorMessage;

  AppState copyWith({
    AppFlowStatus? status,
    UserEntity? user,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return AppState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}

abstract class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class AppStarted extends AppEvent {
  const AppStarted();
}

final class AppLoggedIn extends AppEvent {
  const AppLoggedIn(this.user);

  final UserEntity user;

  @override
  List<Object?> get props => [user];
}

final class AppLoggedOut extends AppEvent {
  const AppLoggedOut();
}

final class AppQuestionnaireCompleted extends AppEvent {
  const AppQuestionnaireCompleted();
}

final class AppSessionRefreshed extends AppEvent {
  const AppSessionRefreshed();
}

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc({
    required this.getCurrentUser,
    required this.getQuestionnaire,
    required this.logout,
  }) : super(const AppState()) {
    on<AppStarted>(_onStarted);
    on<AppLoggedIn>(_onLoggedIn);
    on<AppLoggedOut>(_onLoggedOut);
    on<AppQuestionnaireCompleted>(_onQuestionnaireCompleted);
    on<AppSessionRefreshed>(_onSessionRefreshed);
  }

  final GetCurrentUserUseCase getCurrentUser;
  final GetQuestionnaireUseCase getQuestionnaire;
  final LogoutUseCase logout;

  Future<void> _onStarted(AppStarted event, Emitter<AppState> emit) async {
    emit(state.copyWith(status: AppFlowStatus.unknown));
    final result = await getCurrentUser();
    final user = result.valueOrNull;
    if (user == null) {
      emit(const AppState(status: AppFlowStatus.unauthenticated));
      return;
    }
    await _resolveFlow(user, emit);
  }

  Future<void> _onLoggedIn(AppLoggedIn event, Emitter<AppState> emit) async {
    await _resolveFlow(event.user, emit);
  }

  Future<void> _onLoggedOut(AppLoggedOut event, Emitter<AppState> emit) async {
    final result = await logout();
    result.fold(
      onSuccess: (_) =>
          emit(const AppState(status: AppFlowStatus.unauthenticated)),
      onFailure: (failure) =>
          emit(state.copyWith(errorMessage: failure.message)),
    );
  }

  Future<void> _onQuestionnaireCompleted(
    AppQuestionnaireCompleted event,
    Emitter<AppState> emit,
  ) async {
    emit(state.copyWith(status: AppFlowStatus.breakSession));
  }

  Future<void> _onSessionRefreshed(
    AppSessionRefreshed event,
    Emitter<AppState> emit,
  ) async {
    final user = state.user;
    if (user != null) await _resolveFlow(user, emit);
  }

  Future<void> _resolveFlow(UserEntity user, Emitter<AppState> emit) async {
    final result = await getQuestionnaire(user.id);
    final questionnaire = result.valueOrNull;
    final needsQuestions = questionnaire == null || !questionnaire.isComplete;
    emit(
      AppState(
        status: needsQuestions
            ? AppFlowStatus.questionnaire
            : AppFlowStatus.breakSession,
        user: user,
        errorMessage: result.failureOrNull?.message,
      ),
    );
  }
}
