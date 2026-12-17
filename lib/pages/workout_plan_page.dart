import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/workout_plan.dart';
import '../providers/workout_provider.dart';

/// Halaman Jadwal Latihan Saya (Tab 2) - Fitur CRUD Lengkap.
/// Menampilkan filter hari, bar progres teranimasi (AnimatedContainer), serta kartu latihan dengan fitur checklist, Edit BottomSheet, dan Swipe-to-Delete.
class WorkoutPlanPage extends StatefulWidget {
  const WorkoutPlanPage({super.key});

  @override
  State<WorkoutPlanPage> createState() => _WorkoutPlanPageState();
}

class _WorkoutPlanPageState extends State<WorkoutPlanPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkoutProvider>().loadWorkoutPlans();
    });
  }

  /// Menampilkan ModalBottomSheet untuk mengedit hari, set, repetisi, beban, atau catatan jadwal
  void _showEditSheet(BuildContext context, WorkoutPlan plan) {
    String selectedDay = plan.dayOfWeek;
    final setsController = TextEditingController(text: plan.sets.toString());
    final repsController = TextEditingController(text: plan.reps.toString());
    final weightController = TextEditingController(text: plan.weight.toString());
    final notesController = TextEditingController(text: plan.notes);

    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
                    Text(
                      'Edit: ${plan.exerciseName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: days.contains(selectedDay) ? selectedDay : 'Senin',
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
                    Row(
                      children: [
                        Expanded(child: _numberField(setsController, 'Set')),
                        const SizedBox(width: 10),
                        Expanded(child: _numberField(repsController, 'Repetisi')),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _numberField(weightController, 'Beban (kg)', isDecimal: true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Catatan',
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
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () async {
                          final updatedPlan = plan.copyWith(
                            dayOfWeek: selectedDay,
                            sets: int.tryParse(setsController.text) ?? plan.sets,
                            reps: int.tryParse(repsController.text) ?? plan.reps,
                            weight: double.tryParse(weightController.text) ?? plan.weight,
                            notes: notesController.text.trim(),
                          );

                          await context.read<WorkoutProvider>().updateWorkoutPlan(updatedPlan);
                          if (!context.mounted) return;
                          Navigator.pop(sheetContext);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Jadwal latihan berhasil diperbarui'),
                              backgroundColor: Colors.green,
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
                          'Simpan Perubahan',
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

  /// Menampilkan dialog konfirmasi penghapusan jadwal saat tombol ikon hapus ditekan
  void _confirmDelete(BuildContext context, WorkoutPlan plan) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Hapus Jadwal?', style: TextStyle(color: Colors.white)),
        content: Text(
          'Hapus "${plan.exerciseName}" dari jadwal hari ${plan.dayOfWeek}?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              if (plan.id != null) {
                await context.read<WorkoutProvider>().deleteWorkoutPlan(plan.id!);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Jadwal berhasil dihapus'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  Widget _numberField(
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
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Jadwal Latihan Saya',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: Consumer<WorkoutProvider>(
        builder: (context, provider, _) {
          final plans = provider.filteredPlans;
          final total = plans.length;
          final done = provider.completedCount;
          final progressRatio = total > 0 ? done / total : 0.0;

          return Column(
            children: [
              // Filter horizontal berdasarkan hari (Semua, Senin - Minggu)
              SizedBox(
                height: 54,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  scrollDirection: Axis.horizontal,
                  itemCount: WorkoutProvider.daysList.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final day = WorkoutProvider.daysList[index];
                    final isSelected = provider.selectedDay == day;
                    return ChoiceChip(
                      label: Text(
                        day,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[300],
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFFFF6B00),
                      backgroundColor: const Color(0xFF1E1E1E),
                      onSelected: (_) => provider.setSelectedDay(day),
                    );
                  },
                ),
              ),

              // Kartu Ringkasan Progres dengan AnimatedContainer Progress Bar
              if (total > 0)
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFF6B00).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progres (${provider.selectedDay})',
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          Text(
                            '$done / $total Selesai',
                            style: const TextStyle(
                              color: Color(0xFFFF6B00),
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Stack(
                              children: [
                                Container(
                                  height: 8,
                                  width: constraints.maxWidth,
                                  color: const Color(0xFF2C2C2C),
                                ),
                                // Lebar progress bar berubah halus menggunakan animasi implisit
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOutCubic,
                                  height: 8,
                                  width: constraints.maxWidth * progressRatio,
                                  color: const Color(0xFFFF6B00),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

              // Daftar Jadwal Latihan dengan fitur Swipe-to-Delete
              Expanded(
                child: provider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Color(0xFFFF6B00)),
                      )
                    : plans.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.event_note_outlined,
                                    size: 56,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Belum ada jadwal latihan untuk ${provider.selectedDay}.\nPilih gerakan dari Katalog Latihan untuk menambahkannya.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: Colors.grey, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            itemCount: plans.length,
                            itemBuilder: (context, index) {
                              final plan = plans[index];
                              return Dismissible(
                                key: ValueKey(plan.id ?? '${plan.exerciseId}-$index'),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  alignment: Alignment.centerRight,
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Hapus',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.delete_outline, color: Colors.white),
                                    ],
                                  ),
                                ),
                                onDismissed: (_) async {
                                  if (plan.id != null) {
                                    await provider.deleteWorkoutPlan(plan.id!);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${plan.exerciseName} dihapus dari jadwal'),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                                // Kartu item dengan transisi warna & border saat status selesai diubah
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: plan.isCompleted
                                        ? const Color(0xFF181818)
                                        : const Color(0xFF1E1E1E),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: plan.isCompleted
                                          ? Colors.green.withValues(alpha: 0.4)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Checkbox(
                                        value: plan.isCompleted,
                                        activeColor: const Color(0xFFFF6B00),
                                        onChanged: (_) => provider.toggleCompleted(plan),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              plan.exerciseName,
                                              style: TextStyle(
                                                color: plan.isCompleted
                                                    ? Colors.grey
                                                    : Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                decoration: plan.isCompleted
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${plan.dayOfWeek} • ${plan.sets} Set × ${plan.reps} Reps • ${plan.weight} kg',
                                              style: const TextStyle(
                                                color: Color(0xFFFF6B00),
                                                fontSize: 13,
                                              ),
                                            ),
                                            if (plan.notes.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                'Catatan: ${plan.notes}',
                                                style: TextStyle(
                                                  color: Colors.grey[400],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Edit',
                                        icon: const Icon(Icons.edit_outlined, color: Colors.white70),
                                        onPressed: () => _showEditSheet(context, plan),
                                      ),
                                      IconButton(
                                        tooltip: 'Hapus',
                                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                        onPressed: () => _confirmDelete(context, plan),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}