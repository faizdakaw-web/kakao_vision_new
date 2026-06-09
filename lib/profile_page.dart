import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// --- IMPORT HISTORY SCREEN BIAR BISA DISAMBUNGIN ---
import 'history_screen.dart';
import 'login_screen.dart'; // Ganti sesuai nama file login lu

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _username = "Loading...";

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  // Fungsi buat narik data siapa yang lagi login
  Future<void> _loadUserProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      // Ambil username, kalau kosong defaultnya 'Guest'
      _username = prefs.getString('username') ?? 'Guest';
    });
  }

  // --- FUNGSI LOGOUT (SUDAH DIPERBAIKI) ---
  Future<void> _logout() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // 1. Hapus data session login
    await prefs.remove('username');
    // Jika ada session lain seperti 'isLoggedIn', hapus juga di sini
    // await prefs.clear(); // Opsional: Hapus semua data prefs

    if (!mounted) return;

    // 2. Arahkan balik ke halaman Login dan hapus history halaman sebelumnya
    // Pastikan di main.dart lu sudah daftar routes: {'/login': (context) => LoginScreen()}
    // Atau kalau nggak pakai routes, bisa pakai MaterialPageRoute di bawah ini:
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ), // Ganti ke class Login lu
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF1FBE9,
      ), // Background warna Hijau Pucat (Fresh)
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profil Saya',
          style: TextStyle(
            color: Color(0xFF1B5E20), // Judul Hijau Tua
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1B5E20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // --- KARTU PROFIL UTAMA ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Avatar User
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: const Color(0xFF2ECC71).withOpacity(0.1),
                    child: Text(
                      _username.isNotEmpty ? _username[0].toUpperCase() : '?',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2ECC71),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Nama User yang dinamis
                  Text(
                    _username,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Pengguna Kakao Vision",
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- MENU PENGATURAN ---
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildMenuRow(
                    icon: Icons.history,
                    title: "Riwayat Deteksi",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoryScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuRow(
                    icon: Icons.help_outline,
                    title: "Pusat Bantuan",
                    onTap: () {
                      _showSimplePage(
                        context,
                        "Pusat Bantuan",
                        "Jika Anda mengalami kendala dalam penggunaan aplikasi Kakao Vision, pastikan:\n\n1. Koneksi internet stabil untuk proses deteksi.\n2. Pencahayaan cukup saat mengambil foto.\n3. Fokuskan kamera tepat pada area daun/buah yang terinfeksi.\n\nHubungi Admin: support@kakaovision.com",
                      );
                    },
                  ),
                  const Divider(height: 1),
                  _buildMenuRow(
                    icon: Icons.info_outline,
                    title: "Tentang Aplikasi",
                    onTap: () {
                      _showSimplePage(
                        context,
                        "Tentang Aplikasi",
                        "Kakao Vision v1.0.0\n\nAplikasi ini dikembangkan untuk membantu petani kakao mendeteksi penyakit pada tanaman kakao (seperti Blackpod) menggunakan teknologi Artificial Intelligence (YOLOv8).\n\nSemoga aplikasi ini dapat membantu meningkatkan hasil panen Anda!",
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- TOMBOL LOGOUT ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  _showLogoutDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  foregroundColor: Colors.red,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.red.shade200),
                  ),
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  "Keluar Akun",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget bantuan biar kodingan rapi buat bikin list menu
  Widget _buildMenuRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF2ECC71).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF2ECC71)),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  // Fungsi pembantu buat bikin halaman simpel untuk Bantuan & Tentang Aplikasi
  void _showSimplePage(BuildContext context, String title, String content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFFF1FBE9),
          appBar: AppBar(
            backgroundColor: const Color(0xFF2ECC71),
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
                  color: Color(0xFF1B5E20),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Popup konfirmasi Logout
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Konfirmasi Logout"),
        content: const Text("Apakah Anda yakin ingin keluar dari akun ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Tutup dialog
              _logout(); // Panggil fungsi logout
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("Keluar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
