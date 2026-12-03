import 'package:snabit_task/data/datasources/local/app_database.dart';
import 'package:snabit_task/data/datasources/local/cache_operation.dart';
import 'package:snabit_task/data/models/break_session_model.dart';
import 'package:sqflite/sqflite.dart';

class BreakLocalDataSource {
  const BreakLocalDataSource(this._database);

  final AppDatabase _database;

  Future<BreakSessionModel?> getBreakSession(String userId) async {
    return runCacheOperation<BreakSessionModel?>(() async {
      final db = await _database.database;
      final rows = await db.query(
        'breaks',
        where: 'user_id = ?',
        whereArgs: <Object?>[userId],
        orderBy: 'start_time DESC',
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return BreakSessionModel.fromJson(rows.first);
    });
  }

  Future<void> cacheBreakSession(BreakSessionModel session) async {
    await runCacheOperation<void>(() async {
      final db = await _database.database;
      await db.insert('breaks', <String, Object?>{
        ...session.toJson(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
