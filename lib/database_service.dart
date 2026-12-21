import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'user_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, 'users.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE Users (id TEXT PRIMARY KEY, name TEXT, email TEXT, age INTEGER)',
        );
      },
    );
  }

  Future<void> insertUser(UserModel user) async {
    final db = await database;
    await db.insert('Users', user.toMap());
  }

  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final maps = await db.query('Users', orderBy: 'name');
    return maps.map((map) => UserModel.fromJson(map)).toList();
  }

  Future<void> editUser(UserModel user) async {
    final db = await database;
    await db.update(
      'Users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(String id) async {
    final db = await database;
    await db.delete('Users', where: 'id = ?', whereArgs: [id]);
  }
}
