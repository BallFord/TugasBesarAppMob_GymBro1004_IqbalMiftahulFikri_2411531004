import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/workout_plan.dart';

typedef JsonMap = Map<String, dynamic>;

/// Service untuk sinkronisasi data ke Cloud Firestore secara real-time.
/// Menerapkan konsep offline-first: data utama tetap aman di lokal (SQLite/SharedPreferences).
/// Setelah itu disinkronkan ke cloud saat perangkat terhubung ke internet.
class FirestoreSyncService {
  // Private constructor agar instance hanya dibuat satu kali di seluruh aplikasi
  FirestoreSyncService._();
  static final FirestoreSyncService instance = FirestoreSyncService._();

  // Mengambil instance database Cloud Firestore
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // Mengambil data user yang sedang login dari Firebase Authentication
  User? get _currentUser {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  // Dokumen khusus milik user aktif pada path: users/{uid}
  // Memastikan setiap user hanya mengakses datanya sendiri
  DocumentReference<JsonMap>? get _userDoc {
    final user = _currentUser;
    if (user == null) return null;
    return _db.collection('users').doc(user.uid);
  }

  /// Menyimpan atau memperbarui profil & target latihan user ke dokumen users/{uid}
  Future<void> syncUserProfile({
    String? fitnessGoal,
    int? weeklyTarget,
  }) async {
    try {
      final user = _currentUser;
      final doc = _userDoc;
      if (user == null || doc == null) return;

      final JsonMap data = {
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': (user.displayName != null && user.displayName!.isNotEmpty)
            ? user.displayName!
            : 'GymBro Member',
        'updatedAt': FieldValue.serverTimestamp(), // Waktu sinkronisasi dari server Firebase
      };

      if (fitnessGoal != null) data['fitnessGoal'] = fitnessGoal;
      if (weeklyTarget != null) data['weeklyTarget'] = weeklyTarget;

      // Field lama tidak terhapus saat update sebagian data
      await doc.set(data, SetOptions(merge: true));
    } catch (_) {
      // Error jaringan diabaikan agar aplikasi tetap berjalan mulus dalam mode offline
    }
  }

  /// Mengambil data profil user dari Cloud Firestore (digunakan saat login di perangkat baru)
  Future<JsonMap?> fetchUserProfile() async {
    try {
      final doc = _userDoc;
      if (doc == null) return null;
      final snapshot = await doc.get();
      return snapshot.data();
    } catch (_) {
      return null;
    }
  }

  /// Menyimpan atau memperbarui satu jadwal latihan ke sub-koleksi: users/{uid}/workouts/{id}
  Future<void> syncWorkoutPlan(WorkoutPlan plan) async {
    try {
      final doc = _userDoc;
      if (doc == null || plan.id == null) return;

      await doc.collection('workouts').doc(plan.id.toString()).set({
        ...plan.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  /// Menyinkronkan seluruh daftar jadwal lokal ke Cloud Firestore sekaligus
  Future<void> syncAllWorkouts(List<WorkoutPlan> plans) async {
    for (final plan in plans) {
      await syncWorkoutPlan(plan);
    }
  }

  /// Mengambil seluruh jadwal latihan milik user dari sub-koleksi workouts di Firestore
  Future<List<WorkoutPlan>> fetchWorkoutPlans() async {
    try {
      final doc = _userDoc;
      if (doc == null) return [];
      final snapshot = await doc.collection('workouts').get();
      // Konversi setiap dokumen Firestore menjadi objek model WorkoutPlan
      return snapshot.docs.map((d) => WorkoutPlan.fromMap(d.data())).toList();
    } catch (_) {
      return [];
    }
  }

  /// Menghapus dokumen jadwal latihan dari Firestore berdasarkan ID lokalnya
  Future<void> deleteWorkoutPlan(int id) async {
    try {
      final doc = _userDoc;
      if (doc == null) return;
      await doc.collection('workouts').doc(id.toString()).delete();
    } catch (_) {}
  }
}