import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';

abstract interface class QuestionnaireRepository {
  Future<Result<QuestionnaireEntity>> getQuestionnaire(String userId);

  Future<Result<QuestionnaireEntity>> saveAnswers({
    required String userId,
    required Map<String, String> answers,
    required bool submit,
  });
}
