import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase(this._directoryProvider);

  static final AppDatabase instance = AppDatabase(
    () => getApplicationDocumentsDirectory(),
  );

  final Future<Directory> Function() _directoryProvider;
  Database? _database;

  static const int schemaVersion = 3;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) return existing;
    final opened = await _open();
    _database = opened;
    return opened;
  }

  Future<Database> _open() async {
    final directory = await _directoryProvider();
    final path = p.join(directory.path, 'snabit_app.db');
    return openDatabase(
      path,
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createTables,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT NOT NULL,
        name TEXT NOT NULL,
        token TEXT NOT NULL,
        is_current INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE questionnaires (
        user_id TEXT PRIMARY KEY,
        answers TEXT NOT NULL,
        submitted_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE breaks (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        start_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        is_running INTEGER NOT NULL DEFAULT 1,
        end_time TEXT,
        ended_early INTEGER NOT NULL DEFAULT 0,
        reason TEXT
      )
    ''');
    await db.execute('CREATE INDEX breaks_user_idx ON breaks (user_id)');
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE breaks_new (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          start_time TEXT NOT NULL,
          duration_minutes INTEGER NOT NULL,
          end_time TEXT,
          ended_early INTEGER NOT NULL DEFAULT 0,
          reason TEXT
        )
      ''');
      await db.execute('''
        INSERT INTO breaks_new (
          id, user_id, start_time, duration_minutes, end_time, ended_early, reason
        )
        SELECT id, user_id, start_time, duration_minutes, end_time, ended_early, reason
        FROM breaks
      ''');
      await db.execute('DROP TABLE breaks');
      await db.execute('ALTER TABLE breaks_new RENAME TO breaks');
      await db.execute('CREATE INDEX breaks_user_idx ON breaks (user_id)');
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE breaks ADD COLUMN is_running INTEGER NOT NULL DEFAULT 1',
      );
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
