import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_sync_service.dart';

/// Service untuk mengelola autentikasi pengguna menggunakan Firebase Authentication
/// (Login, Register, Logout, dan pemantauan status sesi pengguna).
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Mengambil objek User yang sedang aktif saat ini (null jika belum login)
  User? get currentUser => _auth.currentUser;

  /// Stream reaktif untuk memantau perubahan status login/logout secara otomatis
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Proses Login menggunakan Email dan Password
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // Sinkronkan profil pengguna ke Cloud Firestore setelah berhasil login
      await FirestoreSyncService.instance.syncUserProfile();
      return credential;
    } on FirebaseAuthException catch (e) {
      // Ubah kode error Firebase menjadi pesan Bahasa Indonesia 
      throw Exception(_mapFirebaseError(e.code));
    } catch (e) {
      throw Exception('Gagal melakukan login. Silakan coba lagi.');
    }
  }

  /// Proses Register sekaligus menyimpan nama tampilan
  Future<UserCredential> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Simpan nama panggilan pengguna ke profil Firebase Auth
      if (displayName != null && displayName.trim().isNotEmpty) {
        await credential.user?.updateDisplayName(displayName.trim());
        await credential.user?.reload();
      }

      // Buat dokumen profil awal pengguna di Cloud Firestore
      await FirestoreSyncService.instance.syncUserProfile();
      return credential;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseError(e.code));
    } catch (e) {
      throw Exception('Gagal mendaftarkan akun. Silakan coba lagi.');
    }
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Kode error bawaan FirebaseAuth ke pesan Bahasa Indonesia
  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password yang dimasukkan salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan gunakan email lain.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan gagal. Coba lagi beberapa saat.';
      default:
        return 'Terjadi kesalahan autentikasi ($code).';
    }
  }
}