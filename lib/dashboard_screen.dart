import 'package:flutter/material.dart';
import 'detection_screen.dart';
import 'history_screen.dart';
import 'disease_info_screen.dart';
import 'guide_screen.dart';
import 'recommendation_screen.dart';
import 'stats_screen.dart';
import 'profile_page.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // --- FUNGSI BARU BUAT BIKIN HALAMAN INFO (TENTANG APLIKASI & HUBUNGI KAMI) ---
  void _showSimplePage(BuildContext context, String title, String content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFFF1FBE9), // Hijau sangat muda
          appBar: AppBar(
            backgroundColor: const Color(0xFF2ECC71), // Hijau terang
            title: Text(title, style: const TextStyle(color: Colors.white)),
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Text(
                content,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: Color(0xFF1B5E20), // Hijau gelap untuk teks
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- FUNGSI PENGATURAN YANG UDAH DI UPDATE ---
  void _showSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: const Text(
              "Pengaturan",
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF2ECC71), // Hijau terang
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          body: ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.person, color: Color(0xFF2ECC71)),
                title: const Text("Profil Pengguna"),
                onTap: () {
                  // Buka halaman profil
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfilePage(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.support_agent,
                  color: Color(0xFF2ECC71),
                ),
                title: const Text(
                  "Hubungi Kami",
                ), // GANTI PASSWORD DIUBAH JADI INI
                onTap: () {
                  // Buka halaman Hubungi Kami
                  _showSimplePage(
                    context,
                    "Hubungi Kami",
                    "Punya pertanyaan, kendala, atau saran untuk aplikasi Kakao Vision?\n\nSilakan hubungi tim kami melalui:\n\n📧 Email: support@kakaovision.com\n📞 WhatsApp: +62 895-6007-90104\n\nKami siap membantu Anda dari hari Senin - Jumat, pukul 08.00 - 17.00 WIB.",
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: Color(0xFF2ECC71),
                ),
                title: const Text("Tentang Aplikasi"),
                onTap: () {
                  // Buka halaman Tentang Aplikasi
                  _showSimplePage(
                    context,
                    "Tentang Aplikasi",
                    "Kakao Vision v1.0.0\n\nAplikasi ini dikembangkan untuk membantu petani kakao mendeteksi penyakit pada tanaman kakao menggunakan teknologi Artificial Intelligence (AI) yang cepat dan akurat.\n\nSemoga aplikasi ini dapat membantu menjaga kesehatan kebun dan meningkatkan hasil panen Anda!",
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.close, color: Colors.grey),
                title: const Text(
                  "Tutup Pengaturan",
                  style: TextStyle(color: Colors.grey),
                ),
                onTap: () =>
                    Navigator.pop(context), // Ini cuma nutup menu pengaturan
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF1FBE9,
      ), // Hijau sangat muda (background)
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // --- HEADER ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Pastikan file logo.png ada di folder assets kamu
                  Image.asset(
                    'assets/images/logo.png',
                    height: 35,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.eco, color: Color(0xFF2ECC71)),
                  ),
                  const Text(
                    'Dashboard',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20), // Hijau tua
                    ),
                  ),
                  // ICON BAUT (SETTINGS)
                  GestureDetector(
                    onTap: () => _showSettings(context),
                    child: const Icon(
                      Icons.settings_outlined,
                      color: Color(0xFF1B5E20),
                      size: 28,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // --- KARTU SELAMAT DATANG (HERO) ---
              Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: const Color(0xFFC8E6C9), // Hijau muda cerah
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(13),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'Selamat datang!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          SizedBox(height: 5),
                          SizedBox(
                            width: 160,
                            child: Text(
                              'Deteksi penyakit kakao dengan cepat dan akurat.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: -10,
                      bottom: 0,
                      child: Image.asset(
                        'assets/images/kakao1.png',
                        height: 140,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(
                              Icons.image,
                              size: 100,
                              color: Color(0xFF2ECC71),
                            ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),
              const Text(
                'Menu Utama',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 15),

              // --- MENU UTAMA (DETEKSI & RIWAYAT) ---
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DetectionScreen(),
                          ),
                        );
                      },
                      child: _buildMenuCard(
                        'Deteksi Sekarang',
                        'Ambil foto / unggah',
                        Icons.camera_alt_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HistoryScreen(),
                          ),
                        );
                      },
                      child: _buildMenuCard(
                        'Riwayat Deteksi',
                        'Lihat hasil deteksi',
                        Icons.assignment_outlined,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),
              const Text(
                'Informasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 15),

              // --- KARTU INFORMASI (KENALI PENYAKIT) ---
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DiseaseInfoScreen(),
                    ),
                  );
                },
                child: _buildWideCard(
                  'Kenali Penyakit Kakao',
                  'Pelajari berbagai jenis penyakit kakao.',
                  'assets/images/kakao2.png',
                ),
              ),

              const SizedBox(height: 25),
              const Text(
                'Fitur Lainnya',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 15),

              // --- GRID FITUR LAINNYA ---
              Row(
                children: [
                  _buildSmallFeature(
                    'Panduan',
                    Icons.menu_book,
                    context,
                    const GuideScreen(),
                  ),
                  _buildSmallFeature(
                    'Rekomendasi',
                    Icons.verified_user_outlined,
                    context,
                    const RecommendationScreen(),
                  ),
                  _buildSmallFeature(
                    'Statistik',
                    Icons.bar_chart,
                    context,
                    const StatsScreen(),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // --- TIPS CARD ---
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9), // Hijau sangat muda
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF2ECC71).withAlpha(77),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      color: Color(0xFF2ECC71),
                      size: 30,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Tips',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          Text(
                            'Pastikan pencahayaan baik saat mengambil gambar agar hasil deteksi lebih akurat.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      // --- BOTTOM NAV ---
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF2ECC71), // Hijau terang
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white.withOpacity(0.6),
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DetectionScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfilePage()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Deteksi',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Riwayat'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }

  // Widget kartu lebar
  Widget _buildWideCard(String title, String sub, String assetPath) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              assetPath,
              height: 40,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.info, color: Color(0xFF2ECC71)),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  // Widget menu utama
  Widget _buildMenuCard(String title, String sub, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 28, color: const Color(0xFF2ECC71)),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: Color(0xFF1B5E20),
            ),
          ),
          const SizedBox(height: 4),
          Text(sub, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }

  // Widget fitur kecil
  Widget _buildSmallFeature(
    String title,
    IconData icon,
    BuildContext context,
    Widget destination,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(5),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: const Color(0xFF2ECC71), size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1B5E20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
