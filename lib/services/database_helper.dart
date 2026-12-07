import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/workout_plan.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gymbro_1004.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE workout_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id TEXT NOT NULL,
        exercise_name TEXT NOT NULL,
        primary_muscle TEXT NOT NULL,
        image_url TEXT,
        day_of_week TEXT NOT NULL,
        sets INTEGER NOT NULL,
        reps INTEGER NOT NULL,
        weight REAL NOT NULL,
        notes TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // CREATE: Tambah jadwal latihan baru
  Future<int> insertWorkoutPlan(WorkoutPlan plan) async {
    final db = await instance.database;
    return await db.insert(
      'workout_plans',
      plan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ: Ambil semua jadwal latihan (urut terbaru)
  Future<List<WorkoutPlan>> getAllWorkoutPlans() async {
    final db = await instance.database;
    final result = await db.query(
      'workout_plans',
      orderBy: 'id DESC',
    );
    return result.map((map) => WorkoutPlan.fromMap(map)).toList();
  }

  // READ BY DAY: Ambil jadwal latihan berdasarkan hari tertentu
  Future<List<WorkoutPlan>> getWorkoutPlansByDay(String dayOfWeek) async {
    final db = await instance.database;
    final result = await db.query(
      'workout_plans',
      where: 'day_of_week = ?',
      whereArgs: [dayOfWeek],
      orderBy: 'id ASC',
    );
    return result.map((map) => WorkoutPlan.fromMap(map)).toList();
  }

  // UPDATE: Perbarui data set, repetisi, beban, catatan, atau status selesai
  Future<int> updateWorkoutPlan(WorkoutPlan plan) async {
    final db = await instance.database;
    return await db.update(
      'workout_plans',
      plan.toMap(),
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  // DELETE: Hapus satu jadwal latihan berdasarkan ID
  Future<int> deleteWorkoutPlan(int id) async {
    final db = await instance.database;
    return await db.delete(
      'workout_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}