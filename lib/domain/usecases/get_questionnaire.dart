import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';
import 'package:snabit_task/domain/repositories/questionnaire_repository.dart';

class GetQuestionnaireUseCase {
  const GetQuestionnaireUseCase(this._repository);

  final QuestionnaireRepository _repository;

  Future<Result<QuestionnaireEntity>> call(String userId) =>
      _repository.getQuestionnaire(userId);
}
