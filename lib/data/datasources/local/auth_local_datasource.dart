import 'package:snabit_task/data/datasources/local/app_database.dart';
import 'package:snabit_task/data/datasources/local/cache_operation.dart';
import 'package:snabit_task/data/models/user_model.dart';
import 'package:sqflite/sqflite.dart';

class AuthLocalDataSource {
  const AuthLocalDataSource(this._database);

  final AppDatabase _database;

  Future<void> cacheCurrentUser(UserModel user) async {
    await runCacheOperation<void>(() async {
      final db = await _database.database;
      await db.transaction((txn) async {
        await txn.update('users', <String, Object?>{'is_current': 0});
        await txn.insert('users', <String, Object?>{
          ...user.toJson(),
          'is_current': 1,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
    });
  }

  Future<UserModel?> getCurrentUser() async {
    return runCacheOperation<UserModel?>(() async {
      final db = await _database.database;
      final rows = await db.query('users', where: 'is_current = 1', limit: 1);
      if (rows.isEmpty) return null;
      return UserModel.fromJson(rows.first);
    });
  }

  Future<void> clearCurrentUser() async {
    await runCacheOperation<void>(() async {
      final db = await _database.database;
      await db.update('users', <String, Object?>{'is_current': 0});
    });
  }
}
