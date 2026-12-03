import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/domain/usecases/end_break_early.dart';
import 'package:snabit_task/domain/usecases/get_break_session.dart';
import 'package:snabit_task/domain/usecases/reset_break.dart';
import 'package:snabit_task/domain/usecases/start_break.dart';

enum BreakViewStatus { initial, loading, ready, ending, failure }

class BreakState extends Equatable {
  const BreakState({
    this.status = BreakViewStatus.initial,
    this.session,
    this.now,
    this.errorMessage,
    this.userId,
  });

  final BreakViewStatus status;
  final BreakSessionEntity? session;
  final DateTime? now;
  final String? errorMessage;
  final String? userId;

  BreakState copyWith({
    BreakViewStatus? status,
    BreakSessionEntity? session,
    DateTime? now,
    String? errorMessage,
    String? userId,
    bool clearSession = false,
    bool clearErrorMessage = false,
  }) {
    return BreakState(
      status: status ?? this.status,
      session: clearSession ? null : session ?? this.session,
      now: now ?? this.now,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      userId: userId ?? this.userId,
    );
  }

  @override
  List<Object?> get props => [status, session, now, errorMessage, userId];
}

abstract class BreakEvent extends Equatable {
  const BreakEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class BreakStarted extends BreakEvent {
  const BreakStarted(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

final class BreakTicked extends BreakEvent {
  const BreakTicked(this.now);

  final DateTime now;

  @override
  List<Object?> get props => [now];
}

final class BreakEndRequested extends BreakEvent {
  const BreakEndRequested(this.reason);

  final String reason;

  @override
  List<Object?> get props => [reason];
}

final class BreakReloadRequested extends BreakEvent {
  const BreakReloadRequested();
}

final class BreakResetRequested extends BreakEvent {
  const BreakResetRequested();
}

final class BreakStartRequested extends BreakEvent {
  const BreakStartRequested();
}

class BreakBloc extends Bloc<BreakEvent, BreakState> {
  BreakBloc({
    required this.getBreakSession,
    required this.endBreakEarly,
    required this.resetBreak,
    required this.startBreak,
  }) : super(const BreakState()) {
    on<BreakStarted>(_onStarted);
    on<BreakTicked>(_onTicked);
    on<BreakEndRequested>(_onEndRequested);
    on<BreakReloadRequested>(_onReloadRequested);
    on<BreakResetRequested>(_onResetRequested);
    on<BreakStartRequested>(_onStartRequested);
  }

  final GetBreakSessionUseCase getBreakSession;
  final EndBreakEarlyUseCase endBreakEarly;
  final ResetBreakUseCase resetBreak;
  final StartBreakUseCase startBreak;

  Future<void> _load(String userId, Emitter<BreakState> emit) async {
    emit(
      state.copyWith(
        status: BreakViewStatus.loading,
        userId: userId,
        clearErrorMessage: true,
      ),
    );
    final result = await getBreakSession(userId);
    final session = result.valueOrNull;
    final now = DateTime.now();
    if (session != null &&
        session.isRunning &&
        session.statusAt(now) == BreakStatus.completed) {
      final resetResult = await resetBreak(userId);
      resetResult.fold(
        onSuccess: (resetSession) => emit(
          state.copyWith(
            status: BreakViewStatus.ready,
            session: resetSession,
            now: DateTime.now(),
            clearErrorMessage: true,
          ),
        ),
        onFailure: (failure) => emit(
          state.copyWith(
            status: BreakViewStatus.failure,
            errorMessage: failure.message,
          ),
        ),
      );
      return;
    }
    result.fold(
      onSuccess: (session) => emit(
        state.copyWith(
          status: BreakViewStatus.ready,
          session: session,
          now: now,
          clearSession: session == null,
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: BreakViewStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onStarted(BreakStarted event, Emitter<BreakState> emit) async {
    await _load(event.userId, emit);
  }

  Future<void> _onTicked(BreakTicked event, Emitter<BreakState> emit) async {
    if (state.status != BreakViewStatus.ready) return;
    final session = state.session;
    final userId = state.userId;
    if (session != null &&
        userId != null &&
        session.isRunning &&
        session.statusAt(event.now) == BreakStatus.completed) {
      emit(state.copyWith(status: BreakViewStatus.loading));
      await _resetAfterTimerEnded(userId, emit);
      return;
    }
    emit(state.copyWith(now: event.now));
  }

  Future<void> _resetAfterTimerEnded(
    String userId,
    Emitter<BreakState> emit,
  ) async {
    final result = await resetBreak(userId);
    result.fold(
      onSuccess: (session) => emit(
        state.copyWith(
          status: BreakViewStatus.ready,
          session: session,
          now: DateTime.now(),
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: BreakViewStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onEndRequested(
    BreakEndRequested event,
    Emitter<BreakState> emit,
  ) async {
    final session = state.session;
    final userId = state.userId;
    if (session == null || userId == null) return;

    if (event.reason.trim().isEmpty) {
      emit(
        state.copyWith(
          status: BreakViewStatus.failure,
          errorMessage: 'Please tell us why you are ending the break early.',
        ),
      );
      return;
    }

    emit(state.copyWith(status: BreakViewStatus.ending));
    final result = await endBreakEarly(
      userId: userId,
      breakId: session.id,
      reason: event.reason.trim(),
    );
    result.fold(
      onSuccess: (updated) => emit(
        state.copyWith(
          status: BreakViewStatus.ready,
          session: updated,
          now: DateTime.now(),
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: BreakViewStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onReloadRequested(
    BreakReloadRequested event,
    Emitter<BreakState> emit,
  ) async {
    final userId = state.userId;
    if (userId != null) await _load(userId, emit);
  }

  Future<void> _onResetRequested(
    BreakResetRequested event,
    Emitter<BreakState> emit,
  ) async {
    final userId = state.userId;
    if (userId == null) return;
    emit(state.copyWith(status: BreakViewStatus.loading));
    final result = await resetBreak(userId);
    result.fold(
      onSuccess: (session) => emit(
        state.copyWith(
          status: BreakViewStatus.ready,
          session: session,
          now: DateTime.now(),
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: BreakViewStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onStartRequested(
    BreakStartRequested event,
    Emitter<BreakState> emit,
  ) async {
    final userId = state.userId;
    if (userId == null) return;
    emit(state.copyWith(status: BreakViewStatus.loading));
    final result = await startBreak(userId);
    result.fold(
      onSuccess: (session) => emit(
        state.copyWith(
          status: BreakViewStatus.ready,
          session: session,
          now: DateTime.now(),
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: BreakViewStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }
}
