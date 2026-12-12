import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/workout_plan.dart';

typedef JsonMap = Map<String, dynamic>;

class FirestoreSyncService {
  FirestoreSyncService._();
  static final FirestoreSyncService instance = FirestoreSyncService._();

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get _currentUser {
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (_) {
      return null;
    }
  }

  DocumentReference<JsonMap>? get _userDoc {
    final user = _currentUser;
    if (user == null) return null;
    return _db.collection('users').doc(user.uid);
  }

  // Menyimpan atau memperbarui profil user ke koleksi users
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
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (fitnessGoal != null) data['fitnessGoal'] = fitnessGoal;
      if (weeklyTarget != null) data['weeklyTarget'] = weeklyTarget;

      await doc.set(data, SetOptions(merge: true));
    } catch (_) {
      // Abaikan error jaringan agar mode offline tetap berjalan normal
    }
  }

  // Mengambil data profil user dari Firestore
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

  // Menyimpan / memperbarui satu jadwal latihan ke users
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

  // Menyinkronkan seluruh jadwal lokal ke Firestore
  Future<void> syncAllWorkouts(List<WorkoutPlan> plans) async {
    for (final plan in plans) {
      await syncWorkoutPlan(plan);
    }
  }

  // Mengambil daftar jadwal latihan dari Firestore
  Future<List<WorkoutPlan>> fetchWorkoutPlans() async {
    try {
      final doc = _userDoc;
      if (doc == null) return [];
      final snapshot = await doc.collection('workouts').get();
      return snapshot.docs.map((d) => WorkoutPlan.fromMap(d.data())).toList();
    } catch (_) {
      return [];
    }
  }

  // Menghapus dokumen jadwal latihan di Firestore
  Future<void> deleteWorkoutPlan(int id) async {
    try {
      final doc = _userDoc;
      if (doc == null) return;
      await doc.collection('workouts').doc(id.toString()).delete();
    } catch (_) {}
  }
}