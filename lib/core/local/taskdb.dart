import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:taskmanager/core/global/global.dart';
import 'package:taskmanager/module/model/task_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final directory = Directory.current;
      path = join(directory.path, 'data', 'task.db'); //db name task.db

      final dataDir = Directory(join(directory.path, 'data'));
      if (!await dataDir.exists()) {
        await dataDir.create(recursive: true);
      }
    } else {
      path = join(await getDatabasesPath(), 'task.db');
    }

    pr('Database path: $path');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    //create
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firebaseId TEXT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        priority TEXT NOT NULL DEFAULT 'Medium',
        dueDate TEXT,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        createdDate TEXT NOT NULL,
        isSynced INTEGER NOT NULL DEFAULT 0,
        syncAction TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS tasks');
      await _onCreate(db, newVersion);
    }
  }

  Future<void> initialize() async {
    await database;
  }

  Future<int> insertTask(TaskModel task) async {
    final db = await database;
    return await db.insert('tasks', task.toSqliteMap());
  }

  Future<List<TaskModel>> getAllTasks() async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: "syncAction IS NULL OR syncAction != ?",
      whereArgs: ['delete'],
      orderBy: 'createdDate DESC',
    );
    return maps.map((map) => TaskModel.fromMap(map)).toList();
  }

  Future<TaskModel?> getTaskById(int id) async {
    final db = await database;
    final maps = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return TaskModel.fromMap(maps.first);
  }

  Future<TaskModel?> getTaskByFirebaseId(String firebaseId) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'firebaseId = ?',
      whereArgs: [firebaseId],
    );
    if (maps.isEmpty) return null;
    return TaskModel.fromMap(maps.first);
  }

  Future<int> updateTask(TaskModel task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toSqliteMap(),
      where: 'id = ?',
      whereArgs: [int.parse(task.id)],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTaskByFirebaseId(String firebaseId) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'firebaseId = ?',
      whereArgs: [firebaseId],
    );
  }

  Future<List<TaskModel>> getUnsyncedTasks() async {
    final db = await database;
    final maps = await db.query('tasks', where: 'isSynced = ?', whereArgs: [0]);
    return maps.map((map) => TaskModel.fromMap(map)).toList();
  }

  Future<void> markAsSynced(int localId, {String? firebaseId}) async {
    final db = await database;
    final updates = <String, dynamic>{'isSynced': 1, 'syncAction': null};
    if (firebaseId != null) {
      updates['firebaseId'] = firebaseId;
    }
    await db.update('tasks', updates, where: 'id = ?', whereArgs: [localId]);
  }

  Future<void> clearAndInsertAll(List<TaskModel> tasks) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('tasks');
      for (final task in tasks) {
        await txn.insert('tasks', task.toSqliteMap());
      }
    });
  }
}
