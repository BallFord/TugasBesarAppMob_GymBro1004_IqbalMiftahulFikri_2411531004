import 'package:flutter/material.dart';
import '../models/workout_plan.dart';
import '../services/database_helper.dart';
import '../services/firestore_sync_service.dart';

class WorkoutProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  final FirestoreSyncService _firestoreSync = FirestoreSyncService.instance;

  List<WorkoutPlan> _plans = [];
  bool _isLoading = false;
  String _selectedDay = 'Semua';

  List<WorkoutPlan> get allPlans => _plans;
  bool get isLoading => _isLoading;
  String get selectedDay => _selectedDay;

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

  // Daftar jadwal sesuai hari yang dipilih
  List<WorkoutPlan> get filteredPlans {
    if (_selectedDay == 'Semua') {
      return _plans;
    }
    return _plans
        .where((plan) =>
            plan.dayOfWeek.toLowerCase() == _selectedDay.toLowerCase())
        .toList();
  }

  // Hitung jumlah latihan yang sudah selesai pada filter saat ini
  int get completedCount =>
      filteredPlans.where((plan) => plan.isCompleted).length;

  // Mengubah filter hari
  void setSelectedDay(String day) {
    _selectedDay = day;
    notifyListeners();
  }

  // READ: Memuat jadwal dari SQLite dan menyinkronkan dengan Firestore
  Future<void> loadWorkoutPlans() async {
    _isLoading = true;
    notifyListeners();

    try {
      _plans = await _dbHelper.getAllWorkoutPlans();

      if (_plans.isEmpty) {
        final cloudPlans = await _firestoreSync.fetchWorkoutPlans();
        if (cloudPlans.isNotEmpty) {
          for (final plan in cloudPlans) {
            await _dbHelper.insertWorkoutPlan(plan);
          }
          _plans = await _dbHelper.getAllWorkoutPlans();
        }
      } else {
        await _firestoreSync.syncAllWorkouts(_plans);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE: Menambah jadwal latihan baru ke SQLite & Firestore
  Future<void> addWorkoutPlan(WorkoutPlan plan) async {
    final insertedId = await _dbHelper.insertWorkoutPlan(plan);
    final savedPlan = WorkoutPlan.fromMap({
      ...plan.toMap(),
      'id': insertedId,
    });
    await _firestoreSync.syncWorkoutPlan(savedPlan);
    await loadWorkoutPlans();
  }

  // UPDATE: Memperbarui detail set, repetisi, beban, atau catatan
  Future<void> updateWorkoutPlan(WorkoutPlan plan) async {
    await _dbHelper.updateWorkoutPlan(plan);
    await _firestoreSync.syncWorkoutPlan(plan);
    await loadWorkoutPlans();
  }

  // UPDATE STATUS: Tandai latihan selesai / belum selesai
  Future<void> toggleCompleted(WorkoutPlan plan) async {
    final updated = plan.copyWith(isCompleted: !plan.isCompleted);
    await _dbHelper.updateWorkoutPlan(updated);
    await _firestoreSync.syncWorkoutPlan(updated);
    await loadWorkoutPlans();
  }

  // DELETE: Menghapus jadwal latihan dari SQLite & Firestore
  Future<void> deleteWorkoutPlan(int id) async {
    await _dbHelper.deleteWorkoutPlan(id);
    await _firestoreSync.deleteWorkoutPlan(id);
    await loadWorkoutPlans();
  }
}