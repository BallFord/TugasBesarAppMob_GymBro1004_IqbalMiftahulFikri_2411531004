import 'package:flutter/material.dart';
import '../models/workout_plan.dart';
import '../services/database_helper.dart';
import '../services/firestore_sync_service.dart';

/// State Management (Provider) untuk fitur CRUD Jadwal Latihan.
/// Menghubungkan UI dengan database lokal SQLite dan sinkronisasi Cloud Firestore.
class WorkoutProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final FirestoreSyncService _firestoreSync = FirestoreSyncService.instance;

  List<WorkoutPlan> _plans = [];
  bool _isLoading = false;
  String _selectedDay = 'Semua';

  // Getter untuk mengekspos state secara aman (encapsulation)
  List<WorkoutPlan> get allPlans => _plans;
  bool get isLoading => _isLoading;
  String get selectedDay => _selectedDay;

  /// Daftar pilihan hari untuk filter jadwal latihan
  static const List<String> daysList = [
    'Semua',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Mengembalikan daftar jadwal yang sudah difilter berdasarkan hari aktif
  List<WorkoutPlan> get filteredPlans {
    if (_selectedDay == 'Semua') {
      return _plans;
    }
    return _plans
        .where((plan) =>
            plan.dayOfWeek.toLowerCase() == _selectedDay.toLowerCase())
        .toList();
  }

  /// Menghitung jumlah latihan berstatus selesai untuk indikator progres di UI
  int get completedCount =>
      filteredPlans.where((plan) => plan.isCompleted).length;

  /// Mengubah filter hari dan memberi tahu widget pendengar untuk render ulang
  void setSelectedDay(String day) {
    _selectedDay = day;
    notifyListeners();
  }

  /// READ: Memuat seluruh jadwal dari SQLite. Jika SQLite kosong (misal instal ulang), aplikasi akan memulihkan data cadangan dari Cloud Firestore.
  Future<void> loadWorkoutPlans() async {
    _isLoading = true;
    notifyListeners();

    try {
      _plans = await _dbHelper.getAllWorkoutPlans();

      if (_plans.isEmpty) {
        // Restore otomatis dari Cloud Firestore ke SQLite lokal
        final cloudPlans = await _firestoreSync.fetchWorkoutPlans();
        if (cloudPlans.isNotEmpty) {
          for (final plan in cloudPlans) {
            await _dbHelper.insertWorkoutPlan(plan);
          }
          _plans = await _dbHelper.getAllWorkoutPlans();
        }
      } else {
        // Cadangkan jadwal lokal ke Cloud Firestore
        await _firestoreSync.syncAllWorkouts(_plans);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// CREATE: Menambah jadwal latihan baru ke SQLite lalu menyinkronkannya ke Firestore
  Future<void> addWorkoutPlan(WorkoutPlan plan) async {
    final insertedId = await _dbHelper.insertWorkoutPlan(plan);
    final savedPlan = WorkoutPlan.fromMap({
      ...plan.toMap(),
      'id': insertedId,
    });
    await _firestoreSync.syncWorkoutPlan(savedPlan);
    await loadWorkoutPlans();
  }

  /// UPDATE: Memperbarui detail set, repetisi, beban, atau catatan latihan
  Future<void> updateWorkoutPlan(WorkoutPlan plan) async {
    await _dbHelper.updateWorkoutPlan(plan);
    await _firestoreSync.syncWorkoutPlan(plan);
    await loadWorkoutPlans();
  }

  /// UPDATE STATUS: Mengubah status centang selesai / belum selesai pada jadwal
  Future<void> toggleCompleted(WorkoutPlan plan) async {
    final updated = plan.copyWith(isCompleted: !plan.isCompleted);
    await _dbHelper.updateWorkoutPlan(updated);
    await _firestoreSync.syncWorkoutPlan(updated);
    await loadWorkoutPlans();
  }

  /// DELETE: Menghapus jadwal latihan dari SQLite dan Cloud Firestore
  Future<void> deleteWorkoutPlan(int id) async {
    await _dbHelper.deleteWorkoutPlan(id);
    await _firestoreSync.deleteWorkoutPlan(id);
    await loadWorkoutPlans();
  }
}