import 'package:flutter_test/flutter_test.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/domain/usecases/end_break_early.dart';
import 'package:snabit_task/domain/usecases/get_break_session.dart';
import 'package:snabit_task/domain/usecases/reset_break.dart';
import 'package:snabit_task/domain/usecases/start_break.dart';
import 'package:snabit_task/presentation/break_session/break_bloc.dart';

import '../../helpers/in_memory_repositories.dart';

BreakBloc _createBloc(InMemoryBreakRepository repository) => BreakBloc(
  getBreakSession: GetBreakSessionUseCase(repository),
  endBreakEarly: EndBreakEarlyUseCase(repository),
  resetBreak: ResetBreakUseCase(repository),
  startBreak: StartBreakUseCase(repository),
);

void main() {
  group('BreakBloc', () {
    test(
      'reset pauses at full time and Start begins a fresh countdown',
      () async {
        final repository = InMemoryBreakRepository();
        final bloc = _createBloc(repository);
        final loaded = bloc.stream.firstWhere(
          (state) => state.status == BreakViewStatus.ready,
        );
        bloc.add(const BreakStarted('user1'));
        expect((await loaded).session?.isRunning, isTrue);

        final reset = bloc.stream.firstWhere(
          (state) =>
              state.status == BreakViewStatus.ready &&
              state.session?.isRunning == false,
        );
        bloc.add(const BreakResetRequested());
        final paused = await reset;
        expect(
          paused.session?.remainingAt(paused.now!),
          const Duration(minutes: 20),
        );

        final started = bloc.stream.firstWhere(
          (state) =>
              state.status == BreakViewStatus.ready &&
              state.session?.isRunning == true,
        );
        bloc.add(const BreakStartRequested());
        expect(
          (await started).session?.statusAt(DateTime.now()),
          BreakStatus.active,
        );
        await bloc.close();
      },
    );

    test(
      'a timer that expires while the app is closed resets but stays stopped',
      () async {
        final repository = InMemoryBreakRepository()
          ..session = BreakSessionEntity(
            id: 'break1',
            userId: 'user1',
            startTime: DateTime.now().subtract(const Duration(minutes: 21)),
            duration: const Duration(minutes: 20),
          );
        final bloc = _createBloc(repository);
        final restored = bloc.stream.firstWhere(
          (state) =>
              state.status == BreakViewStatus.ready &&
              state.session?.isRunning == false,
        );

        bloc.add(const BreakStarted('user1'));
        final state = await restored;
        expect(state.session?.statusAt(state.now!), BreakStatus.paused);
        expect(
          state.session?.remainingAt(state.now!),
          const Duration(minutes: 20),
        );
        await bloc.close();
      },
    );

    test(
      'a timer that reaches zero resets without automatically starting',
      () async {
        final repository = InMemoryBreakRepository()
          ..session = BreakSessionEntity(
            id: 'break1',
            userId: 'user1',
            startTime: DateTime.now().add(const Duration(minutes: 1)),
            duration: const Duration(minutes: 20),
          );
        final bloc = _createBloc(repository);
        final loaded = bloc.stream.firstWhere(
          (state) => state.status == BreakViewStatus.ready,
        );
        bloc.add(const BreakStarted('user1'));
        final running = await loaded;
        final session = running.session!;
        final reset = bloc.stream.firstWhere(
          (state) =>
              state.status == BreakViewStatus.ready &&
              state.session?.isRunning == false,
        );

        bloc.add(BreakTicked(session.plannedEndTime));
        final paused = await reset;
        expect(
          paused.session?.remainingAt(paused.now!),
          const Duration(minutes: 20),
        );
        expect(paused.session?.isRunning, isFalse);
        await bloc.close();
      },
    );
  });
}
