import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'welcome_screen.dart';
// --- TAMBAHAN IMPORT DISINI ---
import 'profile_page.dart';
// import 'login_screen.dart'; // Aktifkan & sesuaikan jika ada file login
// import 'detection_screen.dart'; // Aktifkan & sesuaikan jika ada file deteksi

void main() async {
  // 1. Pastikan binding inisialisasi duluan
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Nyalakan Firebase sebelum aplikasi running
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("🚀 Firebase Berhasil Terkoneksi dengan Lancar!");
  } catch (e) {
    print("❌ Firebase Inisialisasi Gagal: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deteksi Penyakit Kakao',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Diubah dari cokelat (0xFF5D4037) ke hijau terang (0xFF2ECC71)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2ECC71),
          primary: const Color(0xFF2ECC71),
        ),
        useMaterial3: true,
        fontFamily: 'Poppins',
        // Tambahan scaffoldBackgroundColor biar serasi dengan nuansa hijau muda di dashboard
        scaffoldBackgroundColor: const Color(0xFFF1FBE9),
      ),
      // Mulai dari WelcomeScreen
      home: const WelcomeScreen(),

      // --- TAMBAHAN ROUTES DISINI ---
      // Ini supaya Navigator.pushNamed('/profile') bisa jalan
      routes: {
        '/profile': (context) => const ProfilePage(),
        // '/login': (context) => const LoginScreen(), // Sesuaikan class login lu
        // '/detection': (context) => const DetectionScreen(), // Sesuaikan class deteksi lu
      },
    );
  }
}
