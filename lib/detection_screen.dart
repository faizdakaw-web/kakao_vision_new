import 'dart:io';
import 'dart:typed_data';
import 'dart:convert'; // Tambahan buat baca data dari ImgBB
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http; // Tambahan buat upload ke ImgBB

// --- FIREBASE IMPORTS ---
import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart'; // Ini udah kita pensiunkan

class DetectionScreen extends StatefulWidget {
  const DetectionScreen({super.key});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  File? _image;
  dynamic _yoloModel;
  bool _isModelLoaded = false;
  bool _isDetecting = false;
  bool _hasDetected = false;
  List<dynamic> _recognitions = [];

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _initModel();
  }

  Future<void> _initModel() async {
    try {
      _yoloModel = YOLO(modelPath: 'assets/models/best_float32.tflite');
      await _yoloModel.loadModel();
      setState(() => _isModelLoaded = true);
    } catch (e) {
      debugPrint("Gagal load model: $e");
    }
  }

  // --- FUNGSI UPLOAD KE IMGBB ---
  Future<String?> _uploadKeImgBB(File imageFile) async {
    String apiKey = "242ccfb6263c8669cbb3289d69d70998"; // API KEY LU
    try {
      var uri = Uri.parse("https://api.imgbb.com/1/upload?key=$apiKey");
      var request = http.MultipartRequest('POST', uri);

      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var jsonResult = jsonDecode(responseData);
        return jsonResult['data']['url']; // Ambil link gambar mateng
      } else {
        debugPrint("Gagal upload gambar ke ImgBB: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint("Error pas upload ImgBB: $e");
      return null;
    }
  }

  // --- LOGIKA SIMPAN KE FIRESTORE ---
  Future<void> _uploadAndSaveToFirebase(List<dynamic> results) async {
    if (results.isEmpty || _image == null) return;

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String username = prefs.getString('username') ?? 'guest';

      final firstResult = results.first;
      String label = firstResult['className']?.toString() ?? 'Unknown';
      double confidence =
          double.tryParse(firstResult['confidence'].toString()) ?? 0.0;
      String saran = getSaran(label);

      // 1. Upload Gambar ke ImgBB (Pengganti Firebase Storage)
      debugPrint("Mulai upload ke ImgBB...");
      String? imageUrl = await _uploadKeImgBB(_image!);

      // Kalau gagal upload gambar, berhentiin proses
      if (imageUrl == null) {
        debugPrint("❌ Gagal upload gambar, riwayat tidak disimpan.");
        return;
      }

      // 2. Simpan Data ke Firestore (Tetep gratis!)
      await FirebaseFirestore.instance.collection('history').add({
        'username': username,
        'label': label,
        'confidence': (confidence * 100).toStringAsFixed(2) + '%',
        'image_url': imageUrl,
        'saran': saran,
        'timestamp': FieldValue.serverTimestamp(),
      });

      debugPrint("✅ Data & Gambar berhasil diamankan (ImgBB + Firestore)");
    } catch (e) {
      debugPrint("⚠️ Error Simpan Riwayat: $e");
    }
  }

  Color getClassColor(String className) {
    switch (className.toUpperCase()) {
      case 'HEALTHY':
        return Colors.green;
      case 'BLACKPOD':
        return Colors.red;
      case 'FROSTYPOD':
        return Colors.orange;
      case 'MIRID':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  String getSaran(String className) {
    switch (className.toUpperCase()) {
      case 'BLACKPOD':
        return "Pisahkan buah yang terinfeksi dan bakar untuk cegah spora jamur.";
      case 'FROSTYPOD':
        return "Pangkas pohon pelindung agar sinar matahari masuk dan kurangi kelembaban.";
      case 'MIRID':
        return "Gunakan pestisida nabati atau musuh alami untuk kendalikan hama pengisap.";
      case 'HEALTHY':
        return "Kondisi sangat baik. Teruskan pemupukan organik secara rutin.";
      default:
        return "Lakukan pengamatan berkala.";
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _recognitions = [];
        _hasDetected = false;
      });
    }
  }

  Future<void> _detectImage() async {
    if (_image == null || !_isModelLoaded) return;
    setState(() {
      _isDetecting = true;
      _hasDetected = false;
    });

    try {
      final Uint8List imageBytes = await _image!.readAsBytes();
      final Map<String, dynamic> hasil = await _yoloModel.predict(
        imageBytes,
        confidenceThreshold: 0.4,
        iouThreshold: 0.5,
      );

      setState(() {
        _recognitions = hasil['boxes'] ?? [];
        _isDetecting = false;
        _hasDetected = true;
      });

      // PANGGIL FUNGSI UPLOAD & SIMPAN
      if (_recognitions.isNotEmpty) {
        _uploadAndSaveToFirebase(_recognitions);
      }
    } catch (e) {
      debugPrint("Error: $e");
      setState(() => _isDetecting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF1FBE9,
      ), // Warna Background Hijau Pucat (Fresh)
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Color(0xFF1B5E20),
        ), // Icon Back Hijau Tua
        title: const Text(
          'Deteksi Penyakit Kakao',
          style: TextStyle(
            color: Color(0xFF1B5E20), // Judul Hijau Tua
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Unggah Gambar Kakao",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32), // Label Hijau
                ),
              ),
              const SizedBox(height: 15),
              _buildImageContainer(),
              const SizedBox(height: 20),
              _buildActionButtons(),
              const SizedBox(height: 25),
              const Text(
                "Ringkasan Analisis",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32), // Label Hijau
                ),
              ),
              const Divider(),
              _isDetecting
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2ECC71),
                      ),
                    ) // Loading Hijau
                  : _buildSummaryList(),
              const SizedBox(height: 20),
              _buildDetectButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageContainer() {
    return Container(
      height: 350,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8F5E9),
        ), // Border halus hijau
      ),
      child: _image != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  Center(child: Image.file(_image!, fit: BoxFit.contain)),
                  if (_hasDetected)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: BoundingBoxPainter(
                          _recognitions,
                          getClassColor,
                        ),
                      ),
                    ),
                ],
              ),
            )
          : const Center(
              child: Text(
                "Silakan Ambil Foto",
                style: TextStyle(color: Colors.grey),
              ),
            ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickImage(ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text("Kamera"),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2ECC71), // Button Outline Hijau
              side: const BorderSide(color: Color(0xFF2ECC71)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickImage(ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text("Galeri"),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2ECC71), // Button Outline Hijau
              side: const BorderSide(color: Color(0xFF2ECC71)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetectButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: (_image != null && !_isDetecting) ? _detectImage : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2ECC71), // Tombol Utama Hijau Terang
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          "Mulai Deteksi",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildSummaryList() {
    if (!_hasDetected) return const Text("Data belum dianalisis.");
    if (_recognitions.isEmpty)
      return const Text("✅ Tidak ada objek terdeteksi.");

    final uniqueClasses = _recognitions
        .map((e) => e['className'] as String)
        .toSet()
        .toList();

    return Column(
      children: uniqueClasses.map((className) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: getClassColor(className).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: getClassColor(className).withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                className,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: getClassColor(className),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                getSaran(className),
                style: const TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// --- PAINTER TETAP SAMA (SUDAH BAGUS) ---
class BoundingBoxPainter extends CustomPainter {
  final List<dynamic> recognitions;
  final Color Function(String) colorPicker;
  BoundingBoxPainter(this.recognitions, this.colorPicker);

  @override
  void paint(Canvas canvas, Size size) {
    for (var res in recognitions) {
      String label = res['className'] ?? 'Unknown';
      Color color = colorPicker(label);
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      double left = (res['x1_norm'] ?? 0.0) * size.width;
      double top = (res['y1_norm'] ?? 0.0) * size.height;
      double right = (res['x2_norm'] ?? 0.0) * size.width;
      double bottom = (res['y2_norm'] ?? 0.0) * size.height;

      canvas.drawRect(Rect.fromLTRB(left, top, right, bottom), paint);

      final textPainter = TextPainter(
        text: TextSpan(
          text:
              " $label ${((res['confidence'] ?? 0) * 100).toStringAsFixed(0)}% ",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.drawRect(
        Rect.fromLTWH(
          left,
          top - textPainter.height,
          textPainter.width,
          textPainter.height,
        ),
        Paint()..color = color,
      );
      textPainter.paint(canvas, Offset(left, top - textPainter.height));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
