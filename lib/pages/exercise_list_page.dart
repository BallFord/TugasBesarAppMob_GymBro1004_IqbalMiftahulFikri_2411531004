import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/exercise.dart';
import '../providers/exercise_provider.dart';
import 'exercise_detail_page.dart';

/// Halaman Katalog Latihan (Tab 1).
/// Mengimplementasikan optimasi pencarian Debounce (Timer 400ms) dan tata letak responsif adaptif menggunakan LayoutBuilder.
class ExerciseListPage extends StatefulWidget {
  const ExerciseListPage({super.key});

  @override
  State<ExerciseListPage> createState() => _ExerciseListPageState();
}

class _ExerciseListPageState extends State<ExerciseListPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce; // Timer untuk menunda eksekusi pencarian saat pengguna mengetik cepat

  @override
  void initState() {
    super.initState();
    // Memuat data API setelah frame pertama selesai dirender agar tidak memblokir build awal
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExerciseProvider>().loadExercises();
    });
  }

  @override
  void dispose() {
    // Membatalkan timer dan membersihkan controller untuk mencegah memory leak
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Handler input pencarian dengan Debounce 400 milidetik
  /// Filter baru dijalankan setelah user berhenti mengetik selama 0,4 detik
  void _onSearchChanged(String query, ExerciseProvider provider) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      provider.setSearchQuery(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Katalog Latihan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: Consumer<ExerciseProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              // Kolom Pencarian dengan fitur Debounce
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  onChanged: (value) => _onSearchChanged(value, provider),
                  decoration: InputDecoration(
                    hintText: 'Cari gerakan (contoh: Bench Press, Squat)...',
                    hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                    prefixIcon: const Icon(Icons.search, color: Color(0xFFFF6B00)),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              // Tombol hapus langsung mereset pencarian tanpa menunggu debounce
                              _debounce?.cancel();
                              _searchController.clear();
                              setState(() {});
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Filter horizontal berdasarkan kelompok otot utama
              if (provider.availableMuscles.length > 1)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: provider.availableMuscles.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final muscle = provider.availableMuscles[index];
                      final isSelected = provider.selectedMuscle == muscle;
                      return ChoiceChip(
                        label: Text(
                          muscle,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[300],
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: const Color(0xFFFF6B00),
                        backgroundColor: const Color(0xFF1E1E1E),
                        onSelected: (_) => provider.setSelectedMuscle(muscle),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 8),

              // Daftar gerakan latihan (menangani state Loading, Error, Empty, & Data)
              Expanded(
                child: _buildBody(provider),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Membangun tampilan berdasarkan state dari ExerciseProvider
  Widget _buildBody(ExerciseProvider provider) {
    // 1. State Loading saat mengambil data dari internet
    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF6B00)),
      );
    }

    // 2. State Error saat gagal terhubung ke API (dilengkapi tombol Coba Lagi)
    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: provider.refreshExercises,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B00),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    // 3. State Empty saat hasil pencarian tidak ditemukan
    if (provider.exercises.isEmpty) {
      return const Center(
        child: Text(
          'Gerakan latihan tidak ditemukan.',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // 4. State Data Berhasil Dimuat + LayoutBuilder Responsif
    return RefreshIndicator(
      color: const Color(0xFFFF6B00),
      onRefresh: provider.refreshExercises,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Breakpoint 600px: layar lebar/landscape memakai Grid 2 kolom, portrait memakai List 1 kolom
          final isWideScreen = constraints.maxWidth >= 600;

          if (isWideScreen) {
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 116,
              ),
              itemCount: provider.exercises.length,
              itemBuilder: (context, index) {
                return _ExerciseCard(
                  exercise: provider.exercises[index],
                  margin: EdgeInsets.zero,
                );
              },
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: provider.exercises.length,
            itemBuilder: (context, index) {
              return _ExerciseCard(exercise: provider.exercises[index]);
            },
          );
        },
      ),
    );
  }
}

/// Widget kartu item gerakan latihan dengan animasi transisi Hero pada gambar
class _ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final EdgeInsetsGeometry margin;

  const _ExerciseCard({
    required this.exercise,
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  @override
  Widget build(BuildContext context) {
    final muscleText = exercise.primaryMuscles.isNotEmpty
        ? exercise.primaryMuscles.join(', ')
        : 'Umum';
    final thumbnail = exercise.imageUrls.isNotEmpty ? exercise.imageUrls.first : '';

    return Card(
      color: const Color(0xFF1E1E1E),
      margin: margin,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Navigasi ke halaman detail dengan mengirim objek Exercise
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExerciseDetailPage(exercise: exercise),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Animasi Hero menghubungkan thumbnail kartu dengan gambar di halaman detail
              Hero(
                tag: 'exercise-image-${exercise.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: thumbnail.isNotEmpty
                      ? Image.network(
                          thumbnail,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 68,
                              height: 68,
                              color: const Color(0xFF2C2C2C),
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFFF6B00),
                                  ),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, _, _) => _placeholderImage(),
                        )
                      : _placeholderImage(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      exercise.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.fitness_center, size: 14, color: Color(0xFFFF6B00)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            muscleText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Level: ${exercise.level} • Alat: ${exercise.equipment ?? 'Tanpa alat'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: 68,
      height: 68,
      color: const Color(0xFF2C2C2C),
      child: const Icon(Icons.fitness_center, color: Color(0xFFFF6B00)),
    );
  }
}