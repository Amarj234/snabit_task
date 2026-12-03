import 'package:snabit_task/domain/entities/break_session.dart';

final class BreakSessionModel extends BreakSessionEntity {
  const BreakSessionModel({
    required super.id,
    required super.userId,
    required super.startTime,
    required super.duration,
    super.isRunning,
    super.endTime,
    super.endedEarly,
    super.earlyEndReason,
  });

  factory BreakSessionModel.fromJson(Map<String, Object?> json) {
    return BreakSessionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      duration: Duration(minutes: json['duration_minutes'] as int),
      isRunning: (json['is_running'] as int? ?? 1) == 1,
      endTime: json['end_time'] == null
          ? null
          : DateTime.parse(json['end_time'] as String),
      endedEarly: (json['ended_early'] as int?) == 1,
      earlyEndReason: json['reason'] as String?,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'user_id': userId,
    'start_time': startTime.toIso8601String(),
    'duration_minutes': duration.inMinutes,
    'is_running': isRunning ? 1 : 0,
    'end_time': endTime?.toIso8601String(),
    'ended_early': endedEarly ? 1 : 0,
    'reason': earlyEndReason,
  };
}
