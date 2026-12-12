import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymbro_1004/models/exercise.dart';
import 'package:gymbro_1004/models/workout_plan.dart';
import 'package:gymbro_1004/pages/exercise_detail_page.dart';
import 'package:gymbro_1004/pages/exercise_list_page.dart';
import 'package:gymbro_1004/providers/exercise_provider.dart';
import 'package:gymbro_1004/services/exercise_api_service.dart';
import 'package:provider/provider.dart';

class FakeExerciseApiService extends ExerciseApiService {
  final bool shouldThrowError;

  FakeExerciseApiService({this.shouldThrowError = false});

  @override
  Future<List<Exercise>> fetchExercises() async {
    if (shouldThrowError) {
      throw Exception('Koneksi terputus (simulasi offline)');
    }
    return [
      Exercise(
        id: 'bench_press_1',
        name: 'Barbell Bench Press',
        level: 'intermediate',
        equipment: 'barbell',
        primaryMuscles: ['chest'],
        instructions: [
          'Berbaring datar di atas bangku bench press.',
          'Turunkan barbel perlahan ke arah dada lalu dorong kembali ke atas.',
        ],
      ),
      Exercise(
        id: 'barbell_squat_1',
        name: 'Barbell Full Squat',
        level: 'intermediate',
        equipment: 'barbell',
        primaryMuscles: ['quadriceps'],
        instructions: [
          'Letakkan barbel di punggung atas dan buka kaki selebar bahu.',
          'Tekuk lutut hingga paha sejajar lantai lalu berdiri tegak.',
        ],
      ),
    ];
  }
}

void main() {
  group('Unit Test Model & Provider (dengan Fake Service)', () {
    test('1. Parsing Exercise.fromJson dan konversi WorkoutPlan Map berjalan akurat', () {
      final json = {
        'id': 'pull_up_1',
        'name': 'Pull Up',
        'level': 'beginner',
        'equipment': 'body only',
        'primaryMuscles': ['lats'],
        'instructions': ['Gantung pada palang dan tarik tubuh ke atas.'],
        'images': ['Pull_Up/0.jpg'],
      };

      final exercise = Exercise.fromJson(json);
      expect(exercise.id, 'pull_up_1');
      expect(exercise.name, 'Pull Up');
      expect(exercise.primaryMuscles, ['lats']);
      expect(exercise.imageUrls.first, contains('Pull_Up/0.jpg'));

      final plan = WorkoutPlan(
        id: 1,
        exerciseId: exercise.id,
        exerciseName: exercise.name,
        primaryMuscle: 'lats',
        dayOfWeek: 'Rabu',
        sets: 4,
        reps: 10,
        weight: 0.0,
        isCompleted: true,
        createdAt: '2026-12-13T00:00:00',
      );

      final mapped = plan.toMap();
      final restored = WorkoutPlan.fromMap(mapped);
      expect(restored.exerciseName, 'Pull Up');
      expect(restored.dayOfWeek, 'Rabu');
      expect(restored.sets, 4);
      expect(restored.isCompleted, true);
    });

    test('2. ExerciseProvider memuat data fake API serta memfilter otot dan pencarian', () async {
      final provider = ExerciseProvider(apiService: FakeExerciseApiService());

      await provider.loadExercises();
      expect(provider.isLoading, false);
      expect(provider.errorMessage, isNull);
      expect(provider.exercises.length, 2);

      // Filter berdasarkan otot utama
      provider.setSelectedMuscle('chest');
      expect(provider.exercises.length, 1);
      expect(provider.exercises.first.name, 'Barbell Bench Press');

      // Reset filter otot lalu uji pencarian nama gerakan
      provider.setSelectedMuscle('Semua');
      provider.setSearchQuery('Squat');
      expect(provider.exercises.length, 1);
      expect(provider.exercises.first.name, 'Barbell Full Squat');
    });
  });

  group('Widget Test Halaman UI', () {
    testWidgets('3. ExerciseListPage menampilkan daftar dari fake API dan merespons pencarian',
        (WidgetTester tester) async {
      final provider = ExerciseProvider(apiService: FakeExerciseApiService());

      await tester.pumpWidget(
        ChangeNotifierProvider<ExerciseProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: ExerciseListPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Katalog Latihan'), findsOneWidget);
      expect(find.text('Barbell Bench Press'), findsOneWidget);
      expect(find.text('Barbell Full Squat'), findsOneWidget);

      // Ketik kata kunci pencarian di TextField dan tunggu jeda debounce 400ms selesai
      await tester.enterText(find.byType(TextField), 'Bench');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Barbell Bench Press'), findsOneWidget);
      expect(find.text('Barbell Full Squat'), findsNothing);
    });

    testWidgets('4. ExerciseDetailPage menampilkan informasi detail dan instruksi gerakan',
        (WidgetTester tester) async {
      final sampleExercise = Exercise(
        id: 'deadlift_1',
        name: 'Barbell Deadlift',
        level: 'expert',
        equipment: 'barbell',
        primaryMuscles: ['hamstrings'],
        instructions: [
          'Berdiri di depan barbel dengan kaki selebar pinggul.',
          'Jaga punggung tetap lurus saat mengangkat barbel.',
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ExerciseDetailPage(exercise: sampleExercise),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Barbell Deadlift'), findsNWidgets(2));
      expect(find.text('Otot: hamstrings'), findsOneWidget);
      expect(find.text('Level: expert'), findsOneWidget);
      expect(find.text('Langkah Pelaksanaan'), findsOneWidget);
      expect(
        find.text('Berdiri di depan barbel dengan kaki selebar pinggul.'),
        findsOneWidget,
      );
    });
  });
}