import 'package:equatable/equatable.dart';

enum QuestionType { choice, multiChoice, text }

class QuestionEntity extends Equatable {
  const QuestionEntity({
    required this.id,
    required this.prompt,
    required this.type,
    this.options = const <String>[],
    this.hint,
  });

  final String id;
  final String prompt;
  final QuestionType type;
  final List<String> options;
  final String? hint;

  @override
  List<Object?> get props => [id, prompt, type, options, hint];
}

const List<QuestionEntity> kQuestionnaireQuestions = <QuestionEntity>[
  QuestionEntity(
    id: 'tasks',
    prompt:
        'How many of these tasks have you done before? (select all that apply)',
    type: QuestionType.multiChoice,
    options: <String>[
      'Cutting vegetables',
      'Sweeping',
      'Mopping',
      'Cleaning bathroom',
      'Laundry',
      'Washing dishes',
      'None of the above',
    ],
  ),
  QuestionEntity(
    id: 'has_phone',
    prompt: 'Do you have your own smartphone?',
    type: QuestionType.choice,
    options: <String>['Yes', 'No'],
  ),
  QuestionEntity(
    id: 'can_get_phone',
    prompt: 'Will you be able to get a phone for the job?',
    type: QuestionType.choice,
    options: <String>['Yes', 'No'],
  ),
  QuestionEntity(
    id: 'used_maps',
    prompt: 'Have you ever used Google Maps?',
    type: QuestionType.choice,
    options: <String>['Yes', 'No'],
  ),
  QuestionEntity(
    id: 'date_of_birth',
    prompt: 'Date of birth',
    type: QuestionType.text,
    hint: 'DD     MM     YYYY',
  ),
];

class QuestionnaireEntity extends Equatable {
  const QuestionnaireEntity({
    required this.userId,
    this.answers = const <String, String>{},
    this.submittedAt,
  });

  final String userId;
  final Map<String, String> answers;
  final DateTime? submittedAt;

  bool get isComplete =>
      (answers['tasks']?.trim().isNotEmpty ?? false) &&
      (answers['has_phone']?.trim().isNotEmpty ?? false) &&
      (answers['has_phone'] == 'Yes' ||
          (answers['can_get_phone']?.trim().isNotEmpty ?? false)) &&
      (answers['used_maps']?.trim().isNotEmpty ?? false) &&
      _isValidBirthDate(answers['date_of_birth']);

  bool _isValidBirthDate(String? value) {
    if (value == null) return false;
    final parts = value.split('/');
    if (parts.length != 3 ||
        parts[0].length != 2 ||
        parts[1].length != 2 ||
        parts[2].length != 4) {
      return false;
    }
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return false;
    final date = DateTime.tryParse('${parts[2]}-${parts[1]}-${parts[0]}');
    return date != null &&
        date.day == day &&
        date.month == month &&
        date.year == year &&
        !date.isAfter(DateTime.now());
  }

  int get answeredCount => kQuestionnaireQuestions
      .where((q) => (answers[q.id]?.trim().isNotEmpty ?? false))
      .length;

  String? answerFor(String questionId) => answers[questionId];

  QuestionnaireEntity copyWith({
    String? userId,
    Map<String, String>? answers,
    DateTime? submittedAt,
    bool clearSubmittedAt = false,
  }) {
    return QuestionnaireEntity(
      userId: userId ?? this.userId,
      answers: answers ?? this.answers,
      submittedAt: clearSubmittedAt ? null : submittedAt ?? this.submittedAt,
    );
  }

  @override
  List<Object?> get props => [userId, answers, submittedAt];
}
