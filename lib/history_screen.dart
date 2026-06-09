import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// --- FIREBASE IMPORTS ---
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String? _currentUsername;

  @override
  void initState() {
    super.initState();
    _getUserSession();
  }

  // Mengambil username dari SharedPreferences agar data yang tampil sesuai user
  Future<void> _getUserSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUsername = prefs.getString('username') ?? 'guest';
    });
  }

  // --- MENGHAPUS ITEM RIWAYAT DARI FIREBASE ---
  Future<void> _deleteHistory(String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection('history')
          .doc(docId)
          .delete();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Riwayat berhasil dihapus dari cloud"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF2ECC71), // SnackBar warna Hijau
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Gagal menghapus riwayat. Cek koneksi."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getStatusColor(String label) {
    if (label.toUpperCase() == 'HEALTHY')
      return const Color(0xFF2E7D32); // Hijau Tua
    return Colors.red.shade700;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF1FBE9,
      ), // Background Hijau Pucat sesuai tema
      appBar: AppBar(
        title: const Text(
          "Riwayat Deteksi",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF2ECC71), // AppBar Hijau Terang
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      // MENGGUNAKAN StreamBuilder AGAR DATA REAL-TIME TANPA REFRESH MANUAL
      body: _currentUsername == null
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2ECC71)),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('history')
                  .where(
                    'username',
                    isEqualTo: _currentUsername,
                  ) // Filter per user
                  .orderBy('timestamp', descending: true) // Terbaru di atas
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint("Firestore Error: ${snapshot.error}");
                  return const Center(child: Text("Error memuat data cloud"));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF2ECC71)),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return _buildEmptyState();
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final item = doc.data() as Map<String, dynamic>;
                    final String docId = doc.id;

                    // Parsing tanggal dari Timestamp Firebase
                    DateTime date =
                        (item['timestamp'] as Timestamp?)?.toDate() ??
                        DateTime.now();

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey[200],
                            child: Image.network(
                              item['image_url'] ?? '',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                            ),
                          ),
                        ),
                        title: Text(
                          item['label'] ?? 'Unknown',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _getStatusColor(item['label'] ?? 'Unknown'),
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              "Akurasi: ${item['confidence'] ?? '0%'}",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              "${date.day}/${date.month}/${date.year} - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}",
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_sweep_outlined,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => _showDeleteDialog(docId),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 80,
            color: const Color(
              0xFF2ECC71,
            ).withOpacity(0.3), // Icon kosong warna hijau
          ),
          const SizedBox(height: 15),
          const Text(
            "Belum ada riwayat deteksi",
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF1B5E20), // Teks hijau tua
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Hapus Riwayat?"),
        content: const Text("Data ini akan dihapus permanen dari cloud."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteHistory(docId);
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
