import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // MENGGUNAKAN FIREBASE AUTH, BUKAN HTTP LAGI
import 'package:shared_preferences/shared_preferences.dart';

// --- AKTIFKAN KEMBALI IMPORT ---
import 'register_screen.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Alat penangkap ketikan user
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Daftar user yang diizinkan masuk (Lokal/Offline sebagai cadangan)
  final Map<String, String> _mockDatabase = {
    'admin': '12345',
    'dosen': 'kakao',
    'mahasiswa': 'lulus',
  };

  // --- FUNGSI LOGIN ---
  Future<void> _cekLogin() async {
    String inputUser = _usernameController.text.trim();
    String inputPass = _passwordController.text.trim();

    if (inputUser.isEmpty || inputPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username dan Password tidak boleh kosong!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Menampilkan Loading Indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF2ECC71),
        ), // Diubah ke Hijau
      ),
    );

    bool isSuccess = false;
    String loggedInUser = "";

    try {
      // --- OPERASI JALUR UTAMA: FIREBASE AUTHENTICATION ---
      // Karena Firebase Auth default-nya pakai Email, inputUser lu bertindak sebagai email di sistem Firebase
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: inputUser, password: inputPass);

      // Jika berhasil tembus ke sini, berarti login Firebase sukses
      isSuccess = true;
      // Ambil displayName (username) jika ada, kalau kosong pakai email-nya
      loggedInUser =
          userCredential.user?.displayName ??
          userCredential.user?.email ??
          inputUser;
    } on FirebaseAuthException catch (e) {
      // Jika Firebase menolak (misal akun gak ada / salah pass), lempar ke pengecekan lokal/mock sebagai cadangan UAS
      debugPrint(
        "Firebase Auth gagal (Code: ${e.code}), mencoba login lokal...",
      );
      isSuccess = await _cekLoginLokal(inputUser, inputPass);
      loggedInUser = inputUser;
    } catch (e) {
      // Jika ada error jaringan umum, lari ke pengecekan lokal
      debugPrint("Koneksi gagal total, mencoba login lokal: $e");
      isSuccess = await _cekLoginLokal(inputUser, inputPass);
      loggedInUser = inputUser;
    }

    // Menghapus Loading Indicator
    if (mounted) Navigator.pop(context);

    if (isSuccess) {
      // Menyimpan sesi username ke SharedPreferences
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', loggedInUser);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login Berhasil! 🎉'),
          backgroundColor: Colors.green,
        ),
      );

      // Pindah ke Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username atau Password Salah!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Fungsi pembantu untuk cek login secara Offline (Mock atau data Register lokal)
  Future<bool> _cekLoginLokal(String user, String pass) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedPassword = prefs.getString('user_$user');

    if (savedPassword != null && savedPassword == pass) {
      return true;
    } else if (_mockDatabase.containsKey(user) && _mockDatabase[user] == pass) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF1FBE9,
      ), // Background Hijau Pucat (Fresh)
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_person_rounded,
                size: 100,
                color: Color(0xFF2ECC71), // Icon Diubah ke Hijau
              ),
              const SizedBox(height: 20),
              const Text(
                'Masuk Akun',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20), // Judul Hijau Tua
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _usernameController,
                keyboardType:
                    TextInputType.emailAddress, // Mempermudah ngetik email
                decoration: InputDecoration(
                  labelText: 'Email / Username',
                  labelStyle: const TextStyle(color: Color(0xFF2E7D32)),
                  prefixIcon: const Icon(
                    Icons.person,
                    color: Color(0xFF2ECC71),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xFF2ECC71),
                      width: 2,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: const TextStyle(color: Color(0xFF2E7D32)),
                  prefixIcon: const Icon(Icons.lock, color: Color(0xFF2ECC71)),
                  filled: true,
                  fillColor: Colors.white,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xFF2ECC71),
                      width: 2,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(
                      0xFF2ECC71,
                    ), // Tombol Hijau Terang
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 2,
                  ),
                  onPressed: _cekLogin,
                  child: const Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Belum memiliki akun? ",
                    style: TextStyle(color: Colors.black54),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Daftar Sekarang",
                      style: TextStyle(
                        color: Color(0xFF1B5E20), // Tautan Hijau Tua
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
