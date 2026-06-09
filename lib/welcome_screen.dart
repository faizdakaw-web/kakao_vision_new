import 'package:flutter/material.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  // --- Definisi Warna Tema Baru (Hijau Terang) ---
  static const Color primaryGreen = Color(0xFF2ECC71); // Hijau Utama (Tombol)
  static const Color darkGreen = Color(0xFF1B5E20); // Hijau Tua (Teks Besar)
  static const Color lightGreen = Color(0xFFD5F5E3); // Hijau Pucat (Dot & Icon)
  static const Color bgColorTop = Color(0xFFF1FBE9); // Gradasi Atas
  static const Color bgColorBottom = Color(0xFFD4EFDF); // Gradasi Bawah

  @override
  Widget build(BuildContext context) {
    // Menggunakan Stack untuk menumpuk background, gambar, dan konten teks
    return Scaffold(
      body: Stack(
        children: [
          // --- LAPISAN 1: BACKGROUND GRADASI HIJAU ---
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [bgColorTop, bgColorBottom],
              ),
            ),
          ),

          // --- LAPISAN 2: GAMBAR DAUN SAMAR DI ATAS ---
          Positioned(
            top: 0,
            right: 0,
            child: Opacity(
              opacity: 0.3,
              child: Image.asset('assets/images/bg_leaf_top.png', width: 200),
            ),
          ),

          // --- LAPISAN 3: GAMBAR BACKGROUND BAWAH ---
          Positioned(
            bottom: -20,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/bg_bottom.png',
              fit: BoxFit.cover,
            ),
          ),

          // --- LAPISAN 4: KONTEN UTAMA (Logo & Teks) ---
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  // 1. LOGO / GAMBAR TENGAH
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 280,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // 2. TEKS "WELCOME"
                  const Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: darkGreen, // Sekarang warna Hijau Tua
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. TEKS SUB-TITLE
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      'Smart detection for healthier cocoa, better yields.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: Color(0xFF2D5A27), // Hijau Daun
                        height: 1.4,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 4. INDIKATOR DOT (PAGINATION)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDot(true), // Dot aktif
                      const SizedBox(width: 8),
                      _buildDot(false),
                      const SizedBox(width: 8),
                      _buildDot(false),
                    ],
                  ),
                  const Spacer(),
                  // 5. TOMBOL "GET STARTED"
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen, // Tombol jadi Hijau
                          foregroundColor: Colors.white,
                          elevation: 8,
                          shadowColor: Colors.black54,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () {
                          // Navigasi ke Halaman Login
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            // Icon Daun di kiri
                            Padding(
                              padding: EdgeInsets.only(left: 10.0),
                              child: Icon(
                                Icons.eco_outlined,
                                size: 28,
                                color: Colors.white,
                              ),
                            ),
                            // Teks di tengah
                            Text(
                              'Get Started',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            // Icon Panah di kanan
                            Padding(
                              padding: EdgeInsets.only(right: 10.0),
                              child: Icon(
                                Icons.arrow_forward_ios,
                                size: 22,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget untuk membuat dot indikator
  Widget _buildDot(bool isActive) {
    return Container(
      width: isActive ? 14 : 10,
      height: 10,
      decoration: BoxDecoration(
        color: isActive ? primaryGreen : lightGreen,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
