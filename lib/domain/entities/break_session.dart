import 'package:equatable/equatable.dart';

enum BreakStatus { upcoming, active, paused, endedEarly, completed }

class BreakSessionEntity extends Equatable {
  const BreakSessionEntity({
    required this.id,
    required this.userId,
    required this.startTime,
    required this.duration,
    this.isRunning = true,
    this.endTime,
    this.endedEarly = false,
    this.earlyEndReason,
  });

  final String id;
  final String userId;
  final DateTime startTime;
  final Duration duration;
  final bool isRunning;
  final DateTime? endTime;
  final bool endedEarly;
  final String? earlyEndReason;

  DateTime get plannedEndTime => startTime.add(duration);

  bool get isFinished => endTime != null || endedEarly;

  BreakStatus statusAt(DateTime now) {
    if (endTime != null || endedEarly) return BreakStatus.endedEarly;
    if (!isRunning) return BreakStatus.paused;
    if (now.isBefore(startTime)) return BreakStatus.upcoming;
    if (now.isBefore(plannedEndTime)) return BreakStatus.active;
    return BreakStatus.completed;
  }

  Duration remainingAt(DateTime now) {
    if (endTime != null || endedEarly) return Duration.zero;
    if (!isRunning) return duration;
    final target = endTime ?? plannedEndTime;
    final remaining = target.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  double progressAt(DateTime now) {
    if (duration.inMilliseconds <= 0) return 1;
    if (!isRunning) return 0;
    final elapsed = now.difference(startTime).inMilliseconds;
    final clamped = elapsed.clamp(0, duration.inMilliseconds);
    return clamped / duration.inMilliseconds;
  }

  BreakSessionEntity copyWith({
    String? id,
    String? userId,
    DateTime? startTime,
    Duration? duration,
    bool? isRunning,
    DateTime? endTime,
    bool? endedEarly,
    String? earlyEndReason,
  }) {
    return BreakSessionEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      startTime: startTime ?? this.startTime,
      duration: duration ?? this.duration,
      isRunning: isRunning ?? this.isRunning,
      endTime: endTime ?? this.endTime,
      endedEarly: endedEarly ?? this.endedEarly,
      earlyEndReason: earlyEndReason ?? this.earlyEndReason,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    startTime,
    duration,
    isRunning,
    endTime,
    endedEarly,
    earlyEndReason,
  ];
}
