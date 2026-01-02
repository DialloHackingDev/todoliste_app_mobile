import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqlite_api.dart';
import 'package:path/path.dart';

class DbHelper {
  static Database? _database;
  //recuperation des donnees
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await getDataBase();
    return _database!;
  }

  //initialisation de la base de donnees
  static Future<Database> getDataBase() async {
    String path = join(await getDatabasesPath(), "todo.db");
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE todos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            task TEXT,
            done INTEGER
          )
        ''');
      },
    );
  }

  //insert une tache
  static Future<int> insertTask(String task) async {
    final db = await getDataBase();
    return await db.insert('todos', {"task": task, "done": 0});
  }

  //modification
  static Future<int> updateTask(int id, int done) async {
    final db = await getDataBase();
    return await db.update(
      'todos',
      {"done": done},
      where: "id=?",
      whereArgs: [id],
    );
  }

  //la suppression d'une tache
  static Future<int> deleteTask(int id) async {
    final db = await getDataBase();
    return await db.delete('todos', where: "id=?", whereArgs: [id]);
  }

  //recuperation de toutes les taches
  static Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await getDataBase();
    return await db.query('todos');
  }
}
