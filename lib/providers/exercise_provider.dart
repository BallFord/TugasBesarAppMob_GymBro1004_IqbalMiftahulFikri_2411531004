import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../services/exercise_api_service.dart';

/// State Management (Provider) untuk Katalog Gerakan Latihan dari REST API.
/// Menggunakan Dependency Injection pada constructor agar mudah diuji dengan Fake Service saat Unit Test.
class ExerciseProvider extends ChangeNotifier {
  final ExerciseApiService _apiService;

  ExerciseProvider({ExerciseApiService? apiService})
      : _apiService = apiService ?? ExerciseApiService();

  List<Exercise> _allExercises = [];
  List<Exercise> _filteredExercises = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedMuscle = 'Semua';

  List<Exercise> get exercises => _filteredExercises;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedMuscle => _selectedMuscle;

  /// Menghasilkan daftar kategori otot utama dari data API
  List<String> get availableMuscles {
    final muscles = <String>{'Semua'};
    for (final ex in _allExercises) {
      if (ex.primaryMuscles.isNotEmpty) {
        muscles.add(ex.primaryMuscles.first);
      }
    }
    return muscles.toList();
  }

  /// Mengambil daftar gerakan latihan dari REST API (dengan caching di memori)
  Future<void> loadExercises() async {
    // Mencegah pemanggilan API berulang jika data sudah dimuat
    if (_allExercises.isNotEmpty) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allExercises = await _apiService.fetchExercises();
      _applyFilters();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memuat ulang data dari API secara paksa (fitur Pull-to-Refresh)
  Future<void> refreshExercises() async {
    _allExercises = [];
    await loadExercises();
  }

  /// Memperbarui kata kunci pencarian dan menjalankan filter
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Memperbarui filter kategori otot dan menjalankan filter
  void setSelectedMuscle(String muscle) {
    _selectedMuscle = muscle;
    _applyFilters();
    notifyListeners();
  }

  /// Logika penyaringan gabungan antara kata kunci pencarian dan kategori otot
  void _applyFilters() {
    _filteredExercises = _allExercises.where((exercise) {
      final matchesSearch = exercise.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase().trim());

      final matchesMuscle = _selectedMuscle == 'Semua' ||
          exercise.primaryMuscles.any(
            (m) => m.toLowerCase() == _selectedMuscle.toLowerCase(),
          );

      return matchesSearch && matchesMuscle;
    }).toList();
  }
}