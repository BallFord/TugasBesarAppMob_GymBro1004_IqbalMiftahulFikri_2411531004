/// Model data untuk Jadwal Latihan Pengguna (CRUD SQLite & Cloud Firestore).
/// Menyimpan detail target set, repetisi, beban (kg), hari latihan, catatan, dan status selesai.
class WorkoutPlan {
  final int? id;
  final String exerciseId;
  final String exerciseName;
  final String primaryMuscle;
  final String imageUrl;
  final String dayOfWeek;
  final int sets;
  final int reps;
  final double weight;
  final String notes;
  final bool isCompleted;
  final String createdAt;

  WorkoutPlan({
    this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.primaryMuscle,
    this.imageUrl = '',
    required this.dayOfWeek,
    this.sets = 3,
    this.reps = 12,
    this.weight = 0.0,
    this.notes = '',
    this.isCompleted = false,
    required this.createdAt,
  });

  /// Konversi dari Map (hasil query SQLite atau dokumen Firestore) ke objek WorkoutPlan.
  /// SQLite menyimpan boolean sebagai INTEGER (1 = true, 0 = false).
  factory WorkoutPlan.fromMap(Map<String, dynamic> map) {
    return WorkoutPlan(
      id: map['id'] as int?,
      exerciseId: map['exercise_id'] as String? ?? '',
      exerciseName: map['exercise_name'] as String? ?? '',
      primaryMuscle: map['primary_muscle'] as String? ?? '',
      imageUrl: map['image_url'] as String? ?? '',
      dayOfWeek: map['day_of_week'] as String? ?? 'Senin',
      sets: map['sets'] as int? ?? 3,
      reps: map['reps'] as int? ?? 12,
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      notes: map['notes'] as String? ?? '',
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      createdAt: map['created_at'] as String? ?? '',
    );
  }

  /// Konversi dari objek WorkoutPlan ke Map (untuk disimpan ke SQLite & Cloud Firestore)
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'exercise_id': exerciseId,
      'exercise_name': exerciseName,
      'primary_muscle': primaryMuscle,
      'image_url': imageUrl,
      'day_of_week': dayOfWeek,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'notes': notes,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt,
    };
  }

  /// Membuat salinan objek WorkoutPlan dengan sebagian atribut yang diperbarui
  WorkoutPlan copyWith({
    int? id,
    String? exerciseId,
    String? exerciseName,
    String? primaryMuscle,
    String? imageUrl,
    String? dayOfWeek,
    int? sets,
    int? reps,
    double? weight,
    String? notes,
    bool? isCompleted,
    String? createdAt,
  }) {
    return WorkoutPlan(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      primaryMuscle: primaryMuscle ?? this.primaryMuscle,
      imageUrl: imageUrl ?? this.imageUrl,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}