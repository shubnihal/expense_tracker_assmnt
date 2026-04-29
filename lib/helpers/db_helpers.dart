import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    }
    _db = await initDB();
    return _db!;
  }

  initDB() async {
    String path = join(await getDatabasesPath(), 'my_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
title TEXT, amount REAL, currency TEXT, category TEXT, sync_status INTEGER DEFAULT 1
      )
    ''');
      },
    );
  }

  // Insert a row into the database
  Future<int> insert(Map<String, dynamic> row) async {
    Database database = await db;
    return await database.insert('expenses', row);
  }

  Future<int> update(int id, Map<String, dynamic> row) async {
    Database database = await db;
    return await database.update(
      'expenses',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    Database database = await db;
    return await database.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // Get offline data

  Future<List<Map<String, dynamic>>> getOfflineData() async {
    Database database = await db;
    return await database.query(
      'expenses',
      where: 'sync_status = ?',
      whereArgs: [1],
    );
  }

  // Sync data to online or cloud

  Future<void> markedAsUploaded(int id) async {
    Database database = await db;
    await database.update(
      'expenses',
      {'sync_status': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getAllData() async {
    Database database = await db;
    return await database.query('expenses');
  }
}
