import 'package:snabit_task/data/datasources/local/app_database.dart';
import 'package:snabit_task/data/datasources/local/cache_operation.dart';
import 'package:snabit_task/data/models/questionnaire_model.dart';
import 'package:sqflite/sqflite.dart';

class QuestionnaireLocalDataSource {
  const QuestionnaireLocalDataSource(this._database);

  final AppDatabase _database;

  Future<QuestionnaireModel?> getQuestionnaire(String userId) async {
    return runCacheOperation<QuestionnaireModel?>(() async {
      final db = await _database.database;
      final rows = await db.query(
        'questionnaires',
        where: 'user_id = ?',
        whereArgs: <Object?>[userId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return QuestionnaireModel.fromJson(rows.first);
    });
  }

  Future<void> cacheQuestionnaire(QuestionnaireModel questionnaire) async {
    await runCacheOperation<void>(() async {
      final db = await _database.database;
      await db.insert(
        'questionnaires',
        questionnaire.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }
}
