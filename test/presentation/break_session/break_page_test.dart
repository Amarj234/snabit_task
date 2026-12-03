import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/domain/usecases/end_break_early.dart';
import 'package:snabit_task/domain/usecases/get_break_session.dart';
import 'package:snabit_task/domain/usecases/reset_break.dart';
import 'package:snabit_task/domain/usecases/start_break.dart';
import 'package:snabit_task/presentation/break_session/break_bloc.dart';
import 'package:snabit_task/presentation/break_session/break_page.dart';

import '../../helpers/in_memory_repositories.dart';

Future<void> _pumpBriefly(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('reset waits for Start before the countdown runs again', (
    tester,
  ) async {
    final repository = InMemoryBreakRepository()
      ..session = BreakSessionEntity(
        id: 'break1',
        userId: 'user1',
        startTime: DateTime.now().subtract(const Duration(minutes: 1)),
        duration: const Duration(minutes: 20),
      );
    final bloc = BreakBloc(
      getBreakSession: GetBreakSessionUseCase(repository),
      endBreakEarly: EndBreakEarlyUseCase(repository),
      resetBreak: ResetBreakUseCase(repository),
      startBreak: StartBreakUseCase(repository),
    )..add(const BreakStarted('user1'));

    await tester.pumpWidget(
      BlocProvider<BreakBloc>.value(
        value: bloc,
        child: const MaterialApp(
          home: BreakPage(userId: 'user1', userName: 'Amar'),
        ),
      ),
    );
    await _pumpBriefly(tester);
    expect(find.text('End my break'), findsOneWidget);

    await tester.tap(find.text('Reset timer'));
    await _pumpBriefly(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Reset timer'));
    await _pumpBriefly(tester);
    expect(find.text('Start break'), findsOneWidget);

    await tester.tap(find.text('Start break'));
    await _pumpBriefly(tester);
    expect(find.text('End my break'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    unawaited(bloc.close());
  });
}
