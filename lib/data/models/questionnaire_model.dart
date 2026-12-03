import 'dart:convert';

import 'package:snabit_task/domain/entities/questionnaire.dart';

final class QuestionnaireModel extends QuestionnaireEntity {
  const QuestionnaireModel({
    required super.userId,
    super.answers,
    super.submittedAt,
  });

  factory QuestionnaireModel.fromEntity(QuestionnaireEntity entity) {
    return QuestionnaireModel(
      userId: entity.userId,
      answers: Map<String, String>.from(entity.answers),
      submittedAt: entity.submittedAt,
    );
  }

  factory QuestionnaireModel.fromJson(Map<String, Object?> json) {
    final decoded = jsonDecode(json['answers'] as String? ?? '{}');
    return QuestionnaireModel(
      userId: json['user_id'] as String,
      answers: Map<String, String>.from(
        (decoded as Map).map(
          (key, value) => MapEntry(key as String, value as String),
        ),
      ),
      submittedAt: json['submitted_at'] == null
          ? null
          : DateTime.parse(json['submitted_at'] as String),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'user_id': userId,
    'answers': jsonEncode(answers),
    'submitted_at': submittedAt?.toIso8601String(),
  };
}
