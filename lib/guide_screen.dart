import 'package:flutter/material.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  int _currentStep = 0;

  // Fungsi untuk lanjut ke langkah berikutnya
  void _nextStep() {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
    }
  }

  // Fungsi untuk balik ke langkah sebelumnya
  void _prevStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- BACKGROUND HIJAU PUCAT ---
      backgroundColor: const Color(0xFFF1FBE9),
      appBar: AppBar(
        title: const Text(
          "Panduan Budidaya",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        // --- APPBAR HIJAU TERANG ---
        backgroundColor: const Color(0xFF2ECC71),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF2ECC71), // Warna angka stepper
          ),
        ),
        child: Stepper(
          type: StepperType.vertical,
          physics: const ClampingScrollPhysics(),
          currentStep: _currentStep,
          onStepContinue: _nextStep,
          onStepCancel: _prevStep,
          // Custom tombol biar lebih rapi
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  if (_currentStep < 3)
                    ElevatedButton(
                      onPressed: details.onStepContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2ECC71),
                      ),
                      child: const Text(
                        "Lanjut",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  const SizedBox(width: 10),
                  if (_currentStep > 0)
                    OutlinedButton(
                      onPressed: details.onStepCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey,
                      ),
                      child: const Text("Kembali"),
                    ),
                ],
              ),
            );
          },
          steps: [
            Step(
              title: const Text(
                "1. Persiapan Lahan & Naungan",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              content: const Text(
                "Lahan dibersihkan dari semak belukar. Tanam pohon pelindung (Lamtoro/Sengon) dengan jarak 3x3 meter, minimal 6 bulan sebelum bibit kakao ditanam agar lahan tidak terlalu panas.",
              ),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            ),
            Step(
              title: const Text(
                "2. Pembuatan Lubang & Pemupukan Dasar",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              content: const Text(
                "Buat lubang tanam 60x60x60 cm. Pisahkan tanah bagian atas dan bawah. Campurkan tanah atas dengan 5-10 kg pupuk kandang matang. Diamkan lubang terbuka selama 2-4 minggu untuk menghilangkan gas racun tanah.",
              ),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            ),
            Step(
              title: const Text(
                "3. Penanaman Bibit Unggul",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              content: const Text(
                "Gunakan bibit klon unggul (seperti MCC 02) usia 4-6 bulan. Sobek polybag dengan pisau tajam, masukkan bibit ke lubang, lalu timbun hingga batas leher akar. Tekan tanah perlahan agar bibit kokoh.",
              ),
              isActive: _currentStep >= 2,
              state: _currentStep > 2 ? StepState.complete : StepState.indexed,
            ),
            Step(
              title: const Text(
                "4. Pemeliharaan & Pemangkasan Rutin",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              content: const Text(
                "Lakukan pemangkasan bentuk (umur 1-2 tahun) untuk membentuk kerangka pohon yang baik. Lakukan juga pemangkasan pemeliharaan untuk membuang wiwilan (tunas air) dan dahan yang terserang penyakit agar sirkulasi udara lancar.",
              ),
              isActive: _currentStep >= 3,
              state: _currentStep == 3 ? StepState.indexed : StepState.complete,
            ),
          ],
        ),
      ),
    );
  }
}
