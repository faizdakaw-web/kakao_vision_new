import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String? _currentUsername;

  @override
  void initState() {
    super.initState();
    _getUserSession();
  }

  // Ambil session user biar datanya gak campur sama orang lain
  Future<void> _getUserSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUsername = prefs.getString('username') ?? 'guest';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1FBE9), // Background Hijau Pucat
      appBar: AppBar(
        title: const Text(
          "Statistik Kebun",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2ECC71), // AppBar Hijau Terang
        centerTitle: true,
        elevation: 0,
      ),
      body: _currentUsername == null
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2ECC71)),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('history')
                  .where('username', isEqualTo: _currentUsername)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildNoDataState();
                }

                // --- PROSES PERHITUNGAN DATA REAL-TIME ---
                final docs = snapshot.data!.docs;
                int totalDetection = docs.length;
                int healthyCount = 0;
                Map<String, int> diseaseFrequency = {};

                for (var doc in docs) {
                  String label = doc['label'] ?? 'Unknown';
                  if (label.toUpperCase() == 'HEALTHY') {
                    healthyCount++;
                  } else {
                    // Hitung frekuensi penyakit
                    diseaseFrequency[label] =
                        (diseaseFrequency[label] ?? 0) + 1;
                  }
                }

                // Cari penyakit terbanyak
                String mostFrequentDisease = "Tidak Ada";
                int maxCount = 0;
                diseaseFrequency.forEach((key, value) {
                  if (value > maxCount) {
                    maxCount = value;
                    mostFrequentDisease = key;
                  }
                });

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        "Ringkasan Kesehatan Kebun Anda",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Data dihitung otomatis berdasarkan riwayat deteksi cloud.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 30),

                      // Kartu Statistik
                      Container(
                        padding: const EdgeInsets.all(20),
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
                            _buildStatRow(
                              "Total Deteksi",
                              "$totalDetection Kali",
                              const Color(0xFF2ECC71),
                            ),
                            const Divider(),
                            _buildStatRow(
                              "Kondisi Sehat",
                              "$healthyCount Kali",
                              Colors.blue,
                            ),
                            const Divider(),
                            _buildStatRow(
                              "Masalah Terbanyak",
                              mostFrequentDisease,
                              Colors.red,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Ilustrasi / Grafik Sederhana
                      Icon(
                        Icons.insights_rounded,
                        size: 120,
                        color: const Color(0xFF2ECC71).withOpacity(0.2),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "Statistik Anda selalu sinkron dengan riwayat cloud.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 15),
          const Text(
            "Belum ada data untuk dihitung.",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
