import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // IMPORT WAJIB
import 'package:firebase_auth/firebase_auth.dart'; // IMPORT FIREBASE AUTH

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  // --- FUNGSI DAFTAR AKUN KE FIREBASE ---
  Future<void> _daftarAkun() async {
    String username = _userController.text.trim();
    String email = _emailController.text.trim();
    String password = _passController.text.trim();

    // Validasi input
    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field tidak boleh kosong!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Indikator Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF2ECC71),
        ), // Loading warna hijau
      ),
    );

    try {
      // 1. PROSES DAFTAR (PASTIKAN UTUH 'createUserWithEmailAndPassword')
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      // Jeda sedikit untuk sinkronisasi token di web browser
      await Future.delayed(const Duration(milliseconds: 500));

      // 2. UPDATE DISPLAY NAME (USERNAME) DI FIREBASE
      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(username);
        await userCredential.user!.reload();
      }

      // 3. SIMPAN KE MEMORI HP/BROWSER
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', username);
      await prefs.setString('email', email);

      // Tutup loading dialog
      if (mounted) Navigator.pop(context);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Akun $username berhasil terdaftar di Firebase! 🔥'),
          backgroundColor: Colors.green,
        ),
      );

      // Balik ke halaman login
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      // Tutup loading dialog jika terjadi error
      if (mounted) Navigator.pop(context);

      String pesanError = "Terjadi kesalahan sistem.";

      // Deteksi error khusus
      if (e.code == 'weak-password') {
        pesanError = "Password terlalu lemah (minimal 6 karakter).";
      } else if (e.code == 'email-already-in-use') {
        pesanError = "Email sudah terdaftar di database.";
      } else if (e.code == 'invalid-email') {
        pesanError = "Format penulisan email salah.";
      } else if (e.code == 'user-not-found') {
        pesanError = "Fungsi tertukar! Ini halaman Register, bukan Login.";
      } else {
        pesanError = "Firebase Error: ${e.message}";
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesanError), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal terhubung: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1FBE9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF1B5E20),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              const Text(
                'Daftar Akun Firebase',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 40),

              _buildTextField(_userController, 'Username', Icons.person),
              const SizedBox(height: 20),

              _buildTextField(_emailController, 'Email', Icons.email),
              const SizedBox(height: 20),

              _buildTextField(
                _passController,
                'Password',
                Icons.lock,
                obscure: true,
              ),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ECC71),
                    foregroundColor: Colors.white,
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: _daftarAkun,
                  child: const Text(
                    'Daftar Sekarang',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFF1B5E20)),
        prefixIcon: Icon(icon, color: const Color(0xFF2ECC71)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF2ECC71), width: 2),
        ),
      ),
    );
  }
}
