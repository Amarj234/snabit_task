import 'package:flutter_test/flutter_test.dart';
import 'package:snabit_task/domain/entities/break_session.dart';

void main() {
  group('BreakSessionEntity', () {
    const duration = Duration(minutes: 20);

    test('counts time spent with the app closed', () {
      final startedAt = DateTime.utc(2026, 1, 1, 12);
      final session = BreakSessionEntity(
        id: 'break1',
        userId: 'user1',
        startTime: startedAt,
        duration: duration,
      );

      expect(
        session.remainingAt(startedAt.add(const Duration(minutes: 2))),
        const Duration(minutes: 18),
      );
    });

    test('a reset timer stays at full duration until started', () {
      final now = DateTime.now();
      final session = BreakSessionEntity(
        id: 'break1',
        userId: 'user1',
        startTime: now.subtract(const Duration(minutes: 5)),
        duration: duration,
        isRunning: false,
      );

      expect(session.statusAt(now), BreakStatus.paused);
      expect(session.remainingAt(now), duration);
      expect(session.progressAt(now), 0);
    });

    test('a running timer is completed at zero and never goes negative', () {
      final startedAt = DateTime.utc(2026, 1, 1, 12);
      final session = BreakSessionEntity(
        id: 'break1',
        userId: 'user1',
        startTime: startedAt,
        duration: duration,
      );
      final afterEnd = startedAt.add(const Duration(minutes: 21));

      expect(session.statusAt(afterEnd), BreakStatus.completed);
      expect(session.remainingAt(afterEnd), Duration.zero);
    });
  });
}
