import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/workout_plan.dart';

/// Helper database lokal SQLite menggunakan pola Singleton.
/// Menjamin hanya ada satu koneksi aktif ke file gymbro_1004.db selama aplikasi berjalan.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Getter asinkron untuk mendapatkan instance Database 
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gymbro_1004.db');
    return _database!;
  }

  /// Menentukan lokasi penyimpanan database di perangkat dan membukanya
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  /// Membuat skema tabel workout_plans saat database pertama kali diinisialisasi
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

  /// CREATE: Menyimpan jadwal latihan baru ke tabel SQLite dan mengembalikan ID baris baru
  Future<int> insertWorkoutPlan(WorkoutPlan plan) async {
    final db = await instance.database;
    return await db.insert(
      'workout_plans',
      plan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// READ: Mengambil seluruh jadwal latihan diurutkan dari yang terbaru
  Future<List<WorkoutPlan>> getAllWorkoutPlans() async {
    final db = await instance.database;
    final result = await db.query(
      'workout_plans',
      orderBy: 'id DESC',
    );
    return result.map((map) => WorkoutPlan.fromMap(map)).toList();
  }

  /// READ BY DAY: Mengambil jadwal latihan yang difilter berdasarkan hari tertentu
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

  /// UPDATE: Memperbarui detail set, repetisi, beban, catatan, atau status selesai berdasarkan ID
  Future<int> updateWorkoutPlan(WorkoutPlan plan) async {
    final db = await instance.database;
    return await db.update(
      'workout_plans',
      plan.toMap(),
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  /// DELETE: Menghapus satu baris jadwal latihan dari SQLite berdasarkan ID
  Future<int> deleteWorkoutPlan(int id) async {
    final db = await instance.database;
    return await db.delete(
      'workout_plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menutup koneksi database SQLite
  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}