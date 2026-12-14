import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exercise.dart';

/// Service jaringan untuk mengambil dataset katalog gerakan latihan dari REST API publik menggunakan package http.
class ExerciseApiService {
  static const String _baseUrl =
      'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json';

  /// Mengambil daftar gerakan latihan via HTTP GET dengan batas waktu 15 detik lalu mem-parsing respons JSON.
  Future<List<Exercise>> fetchExercises() async {
    try {
      final response = await http
          .get(Uri.parse(_baseUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> decodedData = json.decode(response.body);
        return decodedData
            .map((item) => Exercise.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          'Gagal memuat data latihan (Kode status: ${response.statusCode})',
        );
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan saat mengambil data latihan: $e');
    }
  }
}