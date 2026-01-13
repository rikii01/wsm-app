import 'package:flutter/material.dart';
import 'input_kamera_page.dart';
import 'compare_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  // Konstanta Warna Tema Neon agar Konsisten
  static const Color bgColor = Color(0xFF020617);
  static const Color neonBlue = Color(0xFF00F2FF);
  static const Color surfaceColor = Color(0xFF0F172A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // 🖼 Background Image dengan Overlay yang lebih pekat
          Positioned.fill(
            child: Image.asset("assets/bg_kamera.png", fit: BoxFit.cover),
          ),

          // 🔳 Overlay Gradient (Gelap di bawah agar teks terbaca)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [bgColor.withOpacity(0.4), bgColor],
              ),
            ),
          ),

          // 📦 Konten
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  const Text(
                    "PEMBELIAN\nKAMERA\nMIRRORLESS",
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.1,
                      letterSpacing: 2,
                      shadows: [Shadow(color: neonBlue, blurRadius: 15)],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // 🔵 Subtitle
                  Text(
                    "Pilih kamera terbaik dengan metode Weighted Sum Model (WSM).",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 16,
                      letterSpacing: 0.5,
                    ),
                  ),

                  const SizedBox(height: 50),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 60),
                      backgroundColor: neonBlue,
                      foregroundColor: Colors.black,
                      elevation: 10,
                      shadowColor: neonBlue.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const InputKameraPage(), // Hapus const jika error
                        ),
                      );
                    },
                    child: const Text(
                      "INPUT DATA KAMERA",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // 🔘 Tombol Compare Kamera (Outlined Neon)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 60),
                      side: const BorderSide(color: neonBlue, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const ComparePage(), // Hapus const jika error
                        ),
                      );
                    },
                    child: const Text(
                      "SKOR KAMERA",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: neonBlue,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  // 🟨 Subjudul rekomendasi
                  const Text(
                    "REKOMENDASI POPULER",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: neonBlue,
                      letterSpacing: 3,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 🎞 Scroll kamera
                  SizedBox(
                    height: 280,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        buildKameraCard(
                          "assets/kamera1.png",
                          "Sony A6400",
                          "Rp 13.999.000",
                        ),
                        buildKameraCard(
                          "assets/kamera2.png",
                          "Fujifilm X-T30 II",
                          "Rp 14.499.000",
                        ),
                        buildKameraCard(
                          "assets/kamera3.png",
                          "Canon EOS M50 Mk II",
                          "Rp 10.999.000",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔨 Widget Card Kamera Versi Neon
  Widget buildKameraCard(String imgPath, String name, String price) {
    return Container(
      width: 190,
      margin: const EdgeInsets.only(right: 20, bottom: 10),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: neonBlue.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gambar Kamera dengan Clip
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.asset(
              imgPath,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 13,
                    color: neonBlue,
                    fontWeight: FontWeight.w500,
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
