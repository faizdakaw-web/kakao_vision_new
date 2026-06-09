import 'package:flutter/material.dart';
import 'recommendation_screen.dart';

class DiseaseInfoScreen extends StatelessWidget {
  const DiseaseInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- BACKGROUND DIUBAH JADI HIJAU PUCAT ---
      backgroundColor: const Color(0xFFF1FBE9),
      appBar: AppBar(
        title: const Text(
          "Kenali Penyakit Kakao",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        // --- APPBAR DIUBAH JADI HIJAU TERANG ---
        backgroundColor: const Color(0xFF2ECC71),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          _buildDiseaseCard(
            context,
            "Busuk Buah (Black Pod)",
            "Disebabkan oleh jamur Phytophthora palmivora. Muncul bercak cokelat kehitaman pada buah yang meluas dengan cepat.",
            "1. Lakukan sanitasi kebun.\n2. Pangkas dahan yang terlalu rimbun.\n3. Semprot fungisida berbahan aktif Tembaga (Copper).",
            Colors.red,
          ),
          _buildDiseaseCard(
            context,
            "Kanker Batang",
            "Batang tampak membusuk dan mengeluarkan cairan kemerahan seperti darah.",
            "1. Kupas bagian kulit yang sakit sampai bersih.\n2. Oleskan fungisida (bubur bordo) pada bagian yang dikupas.",
            Colors.brown,
          ),
          _buildDiseaseCard(
            context,
            "Vascular Streak Dieback (VSD)",
            "Daun menguning dengan bercak hijau, ranting mulai mati pucuk (dieback).",
            "1. Gunakan bibit klon tahan VSD (Sulawesi 1/2).\n2. Pangkas ranting yang terinfeksi 30cm di bawah bagian yang sakit.",
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseCard(
    BuildContext context,
    String name,
    String detail,
    String treatment,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.only(bottom: 15),
      child: ExpansionTile(
        // Icon depan tetap sesuai kategori penyakit
        leading: Icon(Icons.bug_report, color: color, size: 30),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF1B5E20), // Teks Judul Hijau Tua
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Gejala:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(detail, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 10),
                const Text(
                  "Pengobatan:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2ECC71), // Label Pengobatan Hijau
                  ),
                ),
                Text(treatment, style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 45,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RecommendationScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_bag),
                    label: const Text(
                      "Cari Obat & Pupuk",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2ECC71), // Tombol Hijau
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
