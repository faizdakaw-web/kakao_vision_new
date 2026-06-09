import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart'; // IMPORT JANGAN LUPA BUAT LINK SHOPEE

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({super.key});

  // Fungsi pembantu untuk membuka link Shopee secara aman
  Future<void> _bukaLinkShopee(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Tidak bisa membuka link: $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- BACKGROUND DIUBAH JADI HIJAU PUCAT ---
      backgroundColor: const Color(0xFFF1FBE9),
      appBar: AppBar(
        title: const Text(
          "Rekomendasi Produk",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        // --- APPBAR DIUBAH JADI HIJAU TERANG ---
        backgroundColor: const Color(0xFF2ECC71),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(15),
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        // --- FIX OVERFLOW: Mengatur rasio lebar dan tinggi kartu (lebar: tinggi) ---
        childAspectRatio: 0.75,
        children: [
          _buildProductCard(
            "Pupuk NPK Kakao",
            "Rp 150.000",
            Icons.agriculture,
            Colors.blue,
            "https://shopee.co.id/search?keyword=pupuk%20npk%20kakao", // Link Shopee Pencarian Produk
          ),
          _buildProductCard(
            "Fungisida Tembaga",
            "Rp 85.000",
            Icons.coronavirus,
            Colors.red,
            "https://shopee.co.id/search?keyword=fungisida%20tembaga%20oksida",
          ),
          _buildProductCard(
            "Bibit Klon MCC 02",
            "Rp 15.000",
            Icons.grass,
            Colors.green,
            "https://shopee.co.id/search?keyword=bibit%20kakao%20mcc%2002",
          ),
          _buildProductCard(
            "Gunting Pangkas",
            "Rp 45.000",
            Icons.content_cut,
            Colors.grey,
            "https://shopee.co.id/search?keyword=Gunting%20pangkas%20ranting%20kakao",
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(
    String name,
    String price,
    IconData icon,
    Color color,
    String linkShopee, // Tambah parameter link
  ) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 45, color: color),
            const SizedBox(height: 10),
            // Menggunakan Expanded/Flexible agar text panjang tidak bikin overflow lagi
            Expanded(
              child: Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow
                    .ellipsis, // Jika kepanjangan otomatis jadi titik-titik (...)
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF1B5E20), // Teks Nama Hijau Tua
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              price,
              style: const TextStyle(
                color: Color(0xFF2ECC71), // Teks Harga Hijau Terang
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 38, // Atur tinggi konstan tombol biar seragam
              child: ElevatedButton(
                onPressed: () => _bukaLinkShopee(
                  linkShopee,
                ), // Panggil fungsi redirect ke Shopee
                style: ElevatedButton.styleFrom(
                  // --- TOMBOL DIUBAH JADI HIJAU TERANG ---
                  backgroundColor: const Color(0xFF2ECC71),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "Beli Online",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
