import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';
import 'package:snabit_task/domain/usecases/get_questionnaire.dart';
import 'package:snabit_task/domain/usecases/save_questionnaire.dart';

enum QuestionnaireStatus {
  initial,
  loading,
  ready,
  submitting,
  success,
  failure,
}

class QuestionnaireState extends Equatable {
  const QuestionnaireState({
    this.status = QuestionnaireStatus.initial,
    this.questionnaire,
    this.currentIndex = 0,
    this.errorMessage,
  });

  final QuestionnaireStatus status;
  final QuestionnaireEntity? questionnaire;
  final int currentIndex;
  final String? errorMessage;

  QuestionEntity? get currentQuestion {
    final questionnaire = this.questionnaire;
    if (questionnaire == null) return null;
    if (currentIndex < 0 || currentIndex >= kQuestionnaireQuestions.length) {
      return null;
    }
    return kQuestionnaireQuestions[currentIndex];
  }

  bool get isLastQuestion => currentIndex == kQuestionnaireQuestions.length - 1;

  QuestionnaireState copyWith({
    QuestionnaireStatus? status,
    QuestionnaireEntity? questionnaire,
    int? currentIndex,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return QuestionnaireState(
      status: status ?? this.status,
      questionnaire: questionnaire ?? this.questionnaire,
      currentIndex: currentIndex ?? this.currentIndex,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    questionnaire,
    currentIndex,
    errorMessage,
  ];
}

abstract class QuestionnaireEvent extends Equatable {
  const QuestionnaireEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class QuestionnaireStarted extends QuestionnaireEvent {
  const QuestionnaireStarted(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

final class QuestionnaireAnswerChanged extends QuestionnaireEvent {
  const QuestionnaireAnswerChanged({
    required this.questionId,
    required this.value,
  });

  final String questionId;
  final String value;

  @override
  List<Object?> get props => [questionId, value];
}

final class QuestionnaireNextPressed extends QuestionnaireEvent {
  const QuestionnaireNextPressed();
}

final class QuestionnairePreviousPressed extends QuestionnaireEvent {
  const QuestionnairePreviousPressed();
}

final class QuestionnaireSubmitted extends QuestionnaireEvent {
  const QuestionnaireSubmitted();
}

final class QuestionnaireRetryRequested extends QuestionnaireEvent {
  const QuestionnaireRetryRequested();
}

class QuestionnaireBloc extends Bloc<QuestionnaireEvent, QuestionnaireState> {
  QuestionnaireBloc({
    required this.getQuestionnaire,
    required this.saveQuestionnaire,
  }) : super(const QuestionnaireState()) {
    on<QuestionnaireStarted>(_onStarted);
    on<QuestionnaireAnswerChanged>(_onAnswerChanged);
    on<QuestionnaireNextPressed>(_onNextPressed);
    on<QuestionnairePreviousPressed>(_onPreviousPressed);
    on<QuestionnaireSubmitted>(_onSubmitted);
    on<QuestionnaireRetryRequested>(_onRetryRequested);
  }

  final GetQuestionnaireUseCase getQuestionnaire;
  final SaveQuestionnaireUseCase saveQuestionnaire;
  String? _userId;
  Timer? _autoSaveDebounce;

  @override
  Future<void> close() {
    _autoSaveDebounce?.cancel();
    return super.close();
  }

  Future<void> _onStarted(
    QuestionnaireStarted event,
    Emitter<QuestionnaireState> emit,
  ) async {
    _userId = event.userId;
    emit(state.copyWith(status: QuestionnaireStatus.loading));
    final result = await getQuestionnaire(event.userId);
    result.fold(
      onSuccess: (questionnaire) => emit(
        state.copyWith(
          status: QuestionnaireStatus.ready,
          questionnaire: questionnaire,
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: QuestionnaireStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  void _onAnswerChanged(
    QuestionnaireAnswerChanged event,
    Emitter<QuestionnaireState> emit,
  ) {
    final current = state.questionnaire;
    if (current == null) return;
    final answers = Map<String, String>.from(current.answers);
    answers[event.questionId] = event.value;
    emit(
      state.copyWith(
        questionnaire: current.copyWith(
          answers: answers,
          clearSubmittedAt: true,
        ),
        status: QuestionnaireStatus.ready,
        clearErrorMessage: true,
      ),
    );
    _scheduleAutoSave();
  }

  void _scheduleAutoSave() {
    _autoSaveDebounce?.cancel();
    _autoSaveDebounce = Timer(
      const Duration(milliseconds: 500),
      _persistAnswers,
    );
  }

  Future<void> _persistAnswers() async {
    _autoSaveDebounce?.cancel();
    final questionnaire = state.questionnaire;
    final userId = _userId;
    if (questionnaire == null || userId == null) return;
    await saveQuestionnaire(
      userId: userId,
      answers: questionnaire.answers,
      submit: false,
    );
  }

  void _onNextPressed(
    QuestionnaireNextPressed event,
    Emitter<QuestionnaireState> emit,
  ) {
    unawaited(_persistAnswers());
    if (state.currentIndex < kQuestionnaireQuestions.length - 1) {
      emit(
        state.copyWith(
          currentIndex: state.currentIndex + 1,
          clearErrorMessage: true,
        ),
      );
    }
  }

  void _onPreviousPressed(
    QuestionnairePreviousPressed event,
    Emitter<QuestionnaireState> emit,
  ) {
    if (state.currentIndex > 0) {
      emit(
        state.copyWith(
          currentIndex: state.currentIndex - 1,
          clearErrorMessage: true,
        ),
      );
    }
  }

  Future<void> _onSubmitted(
    QuestionnaireSubmitted event,
    Emitter<QuestionnaireState> emit,
  ) async {
    final questionnaire = state.questionnaire;
    final userId = _userId;
    if (questionnaire == null || userId == null) return;

    if (!questionnaire.isComplete) {
      emit(
        state.copyWith(
          status: QuestionnaireStatus.failure,
          errorMessage: 'Please answer every question before continuing.',
        ),
      );
      return;
    }

    _autoSaveDebounce?.cancel();
    _autoSaveDebounce = null;
    emit(state.copyWith(status: QuestionnaireStatus.submitting));
    final result = await saveQuestionnaire(
      userId: userId,
      answers: questionnaire.answers,
      submit: true,
    );
    result.fold(
      onSuccess: (saved) => emit(
        state.copyWith(
          status: QuestionnaireStatus.success,
          questionnaire: saved,
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: QuestionnaireStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onRetryRequested(
    QuestionnaireRetryRequested event,
    Emitter<QuestionnaireState> emit,
  ) async {
    final userId = _userId;
    if (userId == null) return;
    add(QuestionnaireStarted(userId));
    emit(state.copyWith(status: QuestionnaireStatus.loading));
  }
}
