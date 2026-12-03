import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';
import 'package:snabit_task/domain/repositories/questionnaire_repository.dart';

class SaveQuestionnaireUseCase {
  const SaveQuestionnaireUseCase(this._repository);

  final QuestionnaireRepository _repository;

  Future<Result<QuestionnaireEntity>> call({
    required String userId,
    required Map<String, String> answers,
    required bool submit,
  }) =>
      _repository.saveAnswers(userId: userId, answers: answers, submit: submit);
}
