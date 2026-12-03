import 'package:snabit_task/core/errors/exceptions.dart';
import 'package:snabit_task/core/errors/failures.dart';
import 'package:snabit_task/core/typedefs/result.dart';
import 'package:snabit_task/data/datasources/local/questionnaire_local_datasource.dart';
import 'package:snabit_task/data/models/questionnaire_model.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';
import 'package:snabit_task/domain/repositories/questionnaire_repository.dart';

class QuestionnaireRepositoryImpl implements QuestionnaireRepository {
  const QuestionnaireRepositoryImpl(this._local);

  final QuestionnaireLocalDataSource _local;

  @override
  Future<Result<QuestionnaireEntity>> getQuestionnaire(String userId) async {
    try {
      final cached = await _local.getQuestionnaire(userId);
      if (cached != null) return Success<QuestionnaireEntity>(cached);
    } on CacheException catch (error) {
      return ResultError<QuestionnaireEntity>(CacheFailure(error.message));
    }

    return Success<QuestionnaireEntity>(QuestionnaireEntity(userId: userId));
  }

  @override
  Future<Result<QuestionnaireEntity>> saveAnswers({
    required String userId,
    required Map<String, String> answers,
    required bool submit,
  }) async {
    final model = QuestionnaireModel(
      userId: userId,
      answers: Map<String, String>.from(answers),
      submittedAt: submit ? DateTime.now() : null,
    );

    try {
      await _local.cacheQuestionnaire(model);
    } on CacheException catch (error) {
      return ResultError<QuestionnaireEntity>(CacheFailure(error.message));
    }

    return Success<QuestionnaireEntity>(model);
  }
}
