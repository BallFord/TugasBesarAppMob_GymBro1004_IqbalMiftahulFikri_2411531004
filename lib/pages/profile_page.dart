import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/workout_provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_sync_service.dart';

/// Halaman Profil & Target Fitness (Tab 3).
/// Menggabungkan penyimpanan lokal SharedPreferences (key-value) dan Cloud Firestore untuk menyimpan preferensi tujuan latihan serta tombol keluar akun.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  final FirestoreSyncService _firestoreSync = FirestoreSyncService.instance;
  String _fitnessGoal = 'Hipertrofi (Membangun Otot)';
  int _weeklyTarget = 4;

  static const List<String> _goalOptions = [
    'Hipertrofi (Membangun Otot)',
    'Kekuatan (Strength)',
    'Penurunan Berat Badan (Fat Loss)',
    'Kebugaran & Stamina Umum',
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  /// Memuat preferensi target latihan dari SharedPreferences (lokal) dan memulihkan dari Cloud Firestore jika data lokal belum tersedia
  Future<void> _loadPreferences() async {
    await FirebaseAuth.instance.currentUser?.reload();
    final prefs = await SharedPreferences.getInstance();
    final cloudProfile = await _firestoreSync.fetchUserProfile();

    final goal = prefs.getString('fitness_goal') ??
        (cloudProfile?['fitnessGoal'] as String?) ??
        _goalOptions.first;
    final target = prefs.getInt('weekly_target') ??
        (cloudProfile?['weeklyTarget'] as int?) ??
        4;

    await prefs.setString('fitness_goal', goal);
    await prefs.setInt('weekly_target', target);
    await _firestoreSync.syncUserProfile(
      fitnessGoal: goal,
      weeklyTarget: target,
    );

    if (!mounted) return;
    setState(() {
      _fitnessGoal = goal;
      _weeklyTarget = target;
    });
  }

  /// Menyimpan perubahan target latihan ke SharedPreferences dan Cloud Firestore
  Future<void> _savePreferences(String goal, int target) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fitness_goal', goal);
    await prefs.setInt('weekly_target', target);
    await _firestoreSync.syncUserProfile(
      fitnessGoal: goal,
      weeklyTarget: target,
    );

    if (!mounted) return;
    setState(() {
      _fitnessGoal = goal;
      _weeklyTarget = target;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preferensi latihan berhasil disimpan & disinkronkan'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// Menampilkan dialog ubah fokus tujuan dan frekuensi latihan per minggu
  void _showEditPreferencesDialog() {
    String tempGoal = _fitnessGoal;
    int tempTarget = _weeklyTarget;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              title: const Text(
                'Atur Target Latihan',
                style: TextStyle(color: Colors.white),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Fokus Tujuan Latihan',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _goalOptions.contains(tempGoal)
                        ? tempGoal
                        : _goalOptions.first,
                    dropdownColor: const Color(0xFF2C2C2C),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF121212),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _goalOptions
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => tempGoal = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Target Sesi per Minggu: $tempTarget hari',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  Slider(
                    value: tempTarget.toDouble(),
                    min: 1,
                    max: 7,
                    divisions: 6,
                    activeColor: const Color(0xFFFF6B00),
                    label: '$tempTarget hari',
                    onChanged: (val) {
                      setDialogState(() => tempTarget = val.round());
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                    _savePreferences(tempGoal, tempTarget);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Menampilkan konfirmasi sebelum keluar dari akun
  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Keluar Akun?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Anda akan keluar dari akun GymBro1004.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    final displayName = (user?.displayName != null && user!.displayName!.isNotEmpty)
        ? user.displayName!
        : 'GymBro Member';
    final email = user?.email ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Profil & Target',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kartu Informasi Akun dari Firebase Auth
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color(0xFFFF6B00),
                    child: Text(
                      displayName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Ringkasan Statistik Jadwal secara reaktif menggunakan Consumer<WorkoutProvider>
            Consumer<WorkoutProvider>(
              builder: (context, workoutProvider, _) {
                final totalPlans = workoutProvider.allPlans.length;
                final completedPlans = workoutProvider.allPlans
                    .where((p) => p.isCompleted)
                    .length;

                return Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        'Total Jadwal',
                        '$totalPlans Gerakan',
                        Icons.list_alt_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _statCard(
                        'Terselesaikan',
                        '$completedPlans Gerakan',
                        Icons.check_circle_outline_rounded,
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 16),

            // Kartu Preferensi Target Latihan (SharedPreferences & Firestore)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Target Fitness Pribadi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFFFF6B00), size: 20),
                        onPressed: _showEditPreferencesDialog,
                      ),
                    ],
                  ),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 8),
                  const Text(
                    'Fokus Utama',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _fitnessGoal,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Target Frekuensi',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_weeklyTarget hari per minggu',
                    style: const TextStyle(
                      color: Color(0xFFFF6B00),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Tombol Logout
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _confirmLogout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFFF6B00), size: 24),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}