import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../services/exercise_api_service.dart';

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

  List<String> get availableMuscles {
    final muscles = <String>{'Semua'};
    for (final ex in _allExercises) {
      if (ex.primaryMuscles.isNotEmpty) {
        muscles.add(ex.primaryMuscles.first);
      }
    }
    return muscles.toList();
  }

  // Mengambil data gerakan dari API
  Future<void> loadExercises() async {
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

  // Memuat ulang data secara paksa
  Future<void> refreshExercises() async {
    _allExercises = [];
    await loadExercises();
  }

  // Mengubah kata kunci pencarian
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  // Mengubah filter otot utama
  void setSelectedMuscle(String muscle) {
    _selectedMuscle = muscle;
    _applyFilters();
    notifyListeners();
  }

  // Menerapkan pencarian dan filter sekaligus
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