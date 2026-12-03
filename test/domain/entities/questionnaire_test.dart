import 'package:flutter_test/flutter_test.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';

void main() {
  group('QuestionnaireEntity', () {
    test('requires the phone access answer when user has no phone', () {
      const questionnaire = QuestionnaireEntity(
        userId: 'user1',
        answers: <String, String>{
          'tasks': 'Sweeping',
          'has_phone': 'No',
          'used_maps': 'Yes',
          'date_of_birth': '12/05/1990',
        },
      );

      expect(questionnaire.isComplete, isFalse);
    });

    test('accepts complete answers and a valid past birth date', () {
      const questionnaire = QuestionnaireEntity(
        userId: 'user1',
        answers: <String, String>{
          'tasks': 'Sweeping, Laundry',
          'has_phone': 'No',
          'can_get_phone': 'Yes',
          'used_maps': 'No',
          'date_of_birth': '12/05/1990',
        },
      );

      expect(questionnaire.isComplete, isTrue);
      expect(questionnaire.answeredCount, 5);
    });

    test('rejects impossible dates', () {
      const questionnaire = QuestionnaireEntity(
        userId: 'user1',
        answers: <String, String>{
          'tasks': 'Sweeping',
          'has_phone': 'Yes',
          'used_maps': 'Yes',
          'date_of_birth': '31/02/1990',
        },
      );

      expect(questionnaire.isComplete, isFalse);
    });
  });
}
