import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _databaseName = 'study_planner.db';
  static const int _databaseVersion = 1;
  static const String _goalsTable = 'goals';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
    );
    return _database!;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_goalsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject TEXT NOT NULL,
        hours INTEGER NOT NULL,
        done INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<List<Map<String, Object?>>> getGoals() async {
    final db = await database;
    return db.query(_goalsTable, orderBy: 'id ASC');
  }

  Future<int> insertGoal(Map<String, Object?> goal) async {
    final db = await database;
    return db.insert(_goalsTable, goal);
  }

  Future<int> updateGoal(int id, Map<String, Object?> values) async {
    final db = await database;
    return db.update(_goalsTable, values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteGoal(int id) async {
    final db = await database;
    return db.delete(_goalsTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = _database;
    if (db == null) {
      return;
    }

    await db.close();
    _database = null;
  }
}
