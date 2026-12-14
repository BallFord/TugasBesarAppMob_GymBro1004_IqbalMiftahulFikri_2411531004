import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/login_page.dart';
import 'pages/main_navigation_page.dart';
import 'providers/exercise_provider.dart';
import 'providers/workout_provider.dart';
import 'services/auth_service.dart';

/// Entry point utama aplikasi GymBro1004.
/// Memastikan binding widget Flutter siap sebelum menginisialisasi Firebase SDK.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const GymBroApp());
}

/// Root widget aplikasi yang membungkus seluruh pohon widget dengan MultiProvider dan mengatur Dark Mode beserta pengecekan sesi login otomatis.
class GymBroApp extends StatelessWidget {
  const GymBroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      // Mendaftarkan seluruh ChangeNotifierProvider agar dapat diakses dari halaman mana pun
      providers: [
        ChangeNotifierProvider(create: (_) => ExerciseProvider()),
        ChangeNotifierProvider(create: (_) => WorkoutProvider()),
      ],
      child: MaterialApp(
        title: 'GymBro1004',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF121212),
          primaryColor: const Color(0xFFFF6B00),
          fontFamily: 'Poppins',
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFFF6B00),
            secondary: Color(0xFFFF6B00),
            surface: Color(0xFF1E1E1E),
          ),
        ),
        // StreamBuilder memantau status login Firebase secara real-time
        home: StreamBuilder<User?>(
          stream: AuthService().authStateChanges,
          builder: (context, snapshot) {
            // Tampilkan indikator loading saat Firebase sedang mengecek sesi tersimpan
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: Color(0xFF121212),
                body: Center(
                  child: CircularProgressIndicator(color: Color(0xFFFF6B00)),
                ),
              );
            }

            // Jika sesi user ditemukan, langsung arahkan ke halaman utama
            if (snapshot.hasData) {
              return const MainNavigationPage();
            }

            // Jika belum login, arahkan ke halaman Login
            return const LoginPage();
          },
        ),
      ),
    );
  }
}