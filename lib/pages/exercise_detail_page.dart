import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/exercise.dart';
import '../models/workout_plan.dart';
import '../providers/workout_provider.dart';

/// Halaman Detail Gerakan Latihan.
/// Menampilkan gambar demonstrasi dengan animasi transisi Hero, informasi otot & alat, langkah pelaksanaan bernomor, serta tombol untuk menambahkan gerakan ke jadwal latihan.
class ExerciseDetailPage extends StatelessWidget {
  final Exercise exercise;

  const ExerciseDetailPage({super.key, required this.exercise});

  /// Menampilkan ModalBottomSheet berisi form input hari, set, repetisi, beban, dan catatan
  void _showAddToPlanSheet(BuildContext context) {
    String selectedDay = 'Senin';
    final setsController = TextEditingController(text: '3');
    final repsController = TextEditingController(text: '12');
    final weightController = TextEditingController(text: '0');
    final notesController = TextEditingController();

    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Agar sheet terangkat otomatis saat keyboard muncul
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Tambah ke Jadwal Latihan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Dropdown pemilihan hari latihan
                    DropdownButtonFormField<String>(
                      initialValue: selectedDay,
                      dropdownColor: const Color(0xFF2C2C2C),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Hari Latihan',
                        labelStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFF121212),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: days
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedDay = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    // Input angka Set, Repetisi, dan Beban (kg)
                    Row(
                      children: [
                        Expanded(
                          child: _numberField(setsController, 'Set'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _numberField(repsController, 'Repetisi'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _numberField(weightController, 'Beban (kg)', isDecimal: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Input catatan tambahan opsional
                    TextField(
                      controller: notesController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Catatan (opsional)',
                        labelStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFF121212),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Tombol simpan jadwal ke SQLite & Cloud Firestore via WorkoutProvider
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () async {
                          final plan = WorkoutPlan(
                            exerciseId: exercise.id,
                            exerciseName: exercise.name,
                            primaryMuscle: exercise.primaryMuscles.isNotEmpty
                                ? exercise.primaryMuscles.first
                                : 'Umum',
                            imageUrl: exercise.imageUrls.isNotEmpty
                                ? exercise.imageUrls.first
                                : '',
                            dayOfWeek: selectedDay,
                            sets: int.tryParse(setsController.text) ?? 3,
                            reps: int.tryParse(repsController.text) ?? 12,
                            weight: double.tryParse(weightController.text) ?? 0.0,
                            notes: notesController.text.trim(),
                            createdAt: DateTime.now().toIso8601String(),
                          );

                          await context.read<WorkoutProvider>().addWorkoutPlan(plan);
                          if (!context.mounted) return;
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${exercise.name} ditambahkan ke jadwal hari $selectedDay'),
                              backgroundColor: Colors.green[700],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF6B00),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Simpan Jadwal',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Helper pembuat kolom input numerik untuk Set, Repetisi, dan Beban
  static Widget _numberField(
    TextEditingController controller,
    String label, {
    bool isDecimal = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: isDecimal),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
        filled: true,
        fillColor: const Color(0xFF121212),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = exercise.imageUrls.isNotEmpty ? exercise.imageUrls.first : '';

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          exercise.name,
          style: const TextStyle(color: Colors.white, fontSize: 17),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Animasi Hero dengan tag identik dengan halaman Katalog Latihan
            Hero(
              tag: 'exercise-image-${exercise.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            width: double.infinity,
                            height: 220,
                            color: const Color(0xFF1E1E1E),
                            child: const Center(
                              child: CircularProgressIndicator(color: Color(0xFFFF6B00)),
                            ),
                          );
                        },
                        errorBuilder: (_, _, _) => Container(
                          width: double.infinity,
                          height: 160,
                          color: const Color(0xFF1E1E1E),
                          child: const Icon(
                            Icons.fitness_center,
                            size: 48,
                            color: Color(0xFFFF6B00),
                          ),
                        ),
                      )
                    : Container(
                        width: double.infinity,
                        height: 160,
                        color: const Color(0xFF1E1E1E),
                        child: const Icon(
                          Icons.fitness_center,
                          size: 48,
                          color: Color(0xFFFF6B00),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              exercise.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Chip informasi otot utama, tingkat kesulitan, dan peralatan
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _infoChip(Icons.fitness_center, 'Otot: ${exercise.primaryMuscles.join(', ')}'),
                _infoChip(Icons.bar_chart, 'Level: ${exercise.level}'),
                _infoChip(Icons.handyman, 'Alat: ${exercise.equipment ?? 'Tanpa alat'}'),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Langkah Pelaksanaan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            // Daftar langkah instruksi gerakan latihan
            if (exercise.instructions.isEmpty)
              const Text(
                'Tidak ada instruksi tertulis untuk gerakan ini.',
                style: TextStyle(color: Colors.grey),
              )
            else
              ...List.generate(exercise.instructions.length, (index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: const Color(0xFFFF6B00),
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          exercise.instructions[index],
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 24),
          ],
        ),
      ),
      // Tombol aksi utama di bagian bawah layar untuk membuka sheet tambah jadwal
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _showAddToPlanSheet(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B00),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add_task),
              label: const Text(
                'Tambah ke Jadwal Latihan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFFFF6B00)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}