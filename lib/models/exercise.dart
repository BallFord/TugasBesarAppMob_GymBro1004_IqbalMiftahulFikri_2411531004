/// Model data untuk merepresentasikan satu item gerakan latihan dari REST API (free-exercise-db). Dilengkapi factory deserialisasi JSON dan getter pembantu.
class Exercise {
  final String id;
  final String name;
  final String? force;
  final String? level;
  final String? mechanic;
  final String? equipment;
  final String? category;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> instructions;
  final List<String> images;

  /// Base URL repositori gambar gerakan latihan untuk menggabungkan path relatif dari JSON
  static const String _imageBaseUrl =
      'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/';

  Exercise({
    required this.id,
    required this.name,
    this.force,
    this.level,
    this.mechanic,
    this.equipment,
    this.category,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.instructions = const [],
    this.images = const [],
  });

  /// Factory constructor untuk mengonversi Map JSON dari REST API menjadi objek Exercise
  factory Exercise.fromJson(Map<String, dynamic> json) {
    // Helper untuk memastikan field bertipe List dikonversi menjadi List<String>
    List<String> parseStringList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return [];
    }

    return Exercise(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Exercise',
      force: json['force']?.toString(),
      level: json['level']?.toString(),
      mechanic: json['mechanic']?.toString(),
      equipment: json['equipment']?.toString(),
      category: json['category']?.toString(),
      primaryMuscles: parseStringList(json['primaryMuscles']),
      secondaryMuscles: parseStringList(json['secondaryMuscles']),
      instructions: parseStringList(json['instructions']),
      images: parseStringList(json['images']),
    );
  }

  /// Mengubah daftar path relatif gambar menjadi URL lengkap yang siap dimuat Image.network
  List<String> get imageUrls {
    return images
        .where((img) => img.trim().isNotEmpty)
        .map((img) {
          final cleanPath = img.startsWith('/') ? img.substring(1) : img;
          return '$_imageBaseUrl$cleanPath';
        })
        .toList();
  }

  /// Mengambil URL gambar utama pertama (null jika tidak memiliki gambar)
  String? get primaryImageUrl {
    final urls = imageUrls;
    return urls.isNotEmpty ? urls.first : null;
  }

  /// Format label otot utama yang dipisahkan koma untuk ditampilkan di UI
  String get primaryMuscleLabel {
    if (primaryMuscles.isEmpty) return 'General';
    return primaryMuscles.join(', ');
  }

  /// Format label peralatan latihan (default 'Body Only' jika tanpa alat)
  String get equipmentLabel {
    if (equipment == null || equipment!.trim().isEmpty) {
      return 'Body Only';
    }
    return equipment!;
  }
}