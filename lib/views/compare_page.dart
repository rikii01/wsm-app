import 'package:flutter/material.dart';

import '../models/kamera.dart';
import '../models/kriteria.dart';
import '../data/default_kriteria.dart';
import '../services/kriteria_storage.dart';
import '../services/wsm_service.dart';

class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  // Tema warna (samakan dengan page lain biar konsisten)
  static const Color bgColor = Color(0xFF020617);
  static const Color surfaceColor = Color(0xFF0F172A);
  static const Color neonBlue = Color(0xFF00F2FF);

  bool _loading = true;
  List<Kriteria> _kriteriaAktif = [];
  List<Map<String, dynamic>> _hasil = [];

  @override
  void initState() {
    super.initState();
    _loadAndHitung();
  }

  Future<void> _loadAndHitung() async {
    final tambahan = await KriteriaStorage.load();
    final semua = [...defaultKriteria, ...tambahan];

    // Pastikan setiap kamera punya key untuk semua kriteria aktif
    final validIds = semua.map((e) => e.id).toSet();
    for (final cam in kameraList) {
      cam.nilai.removeWhere((key, _) => !validIds.contains(key));
      for (final id in validIds) {
        cam.nilai.putIfAbsent(id, () => 3); // default netral
      }
    }

    final hasil = WSMService.hitungWSM(kameraList, semua);

    setState(() {
      _kriteriaAktif = semua;
      _hasil = hasil;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: bgColor,
        centerTitle: true,
        title: const Text(
          "HASIL PERANGKINGAN",
          style: TextStyle(
            color: neonBlue,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: neonBlue),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: neonBlue.withOpacity(0.2), height: 1),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: kameraList.isEmpty
                  ? _emptyState()
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _kriteriaInfoCard(),
                        const SizedBox(height: 14),
                        _rankingList(),
                        const SizedBox(height: 30),
                      ],
                    ),
            ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: neonBlue.withOpacity(0.25)),
        ),
        child: const Text(
          "Belum ada data kamera.\nSilakan input minimal 2 kamera untuk dibandingkan.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.4),
        ),
      ),
    );
  }

  Widget _kriteriaInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: neonBlue.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Kriteria Aktif",
            style: TextStyle(
              color: neonBlue,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          ..._kriteriaAktif.map((k) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "• ${k.nama}",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  Text(
                    "bobot ${k.bobot} • ${k.isBenefit ? 'Benefit' : 'Cost'}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _rankingList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Ranking Kamera",
          style: TextStyle(
            color: neonBlue,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(_hasil.length, (i) {
          final item = _hasil[i];
          final merk = item['merk'] as String;
          final nilai = item['nilai'] as double;

          final rank = i + 1;
          final isTop = rank == 1;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isTop ? neonBlue : neonBlue.withOpacity(0.18),
                width: isTop ? 1.6 : 1,
              ),
              boxShadow: isTop
                  ? [
                      BoxShadow(
                        color: neonBlue.withOpacity(0.18),
                        blurRadius: 14,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: neonBlue.withOpacity(isTop ? 1 : 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: neonBlue.withOpacity(0.35)),
                  ),
                  child: Text(
                    "$rank",
                    style: TextStyle(
                      color: isTop ? Colors.black : neonBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    merk,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: isTop ? FontWeight.bold : FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Text(
                  nilai.toStringAsFixed(4),
                  style: const TextStyle(
                    color: neonBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
