import 'package:flutter/material.dart';
import '../models/kamera.dart';
import '../models/kriteria.dart';
import '../data/default_kriteria.dart';
import '../services/kriteria_storage.dart';
import 'kriteria_page.dart';

class InputKameraPage extends StatefulWidget {
  const InputKameraPage({super.key});

  @override
  State<InputKameraPage> createState() => _InputKameraPageState();
}

class _InputKameraPageState extends State<InputKameraPage> {
  final TextEditingController merkController = TextEditingController();

  // kriteria yg aktif (default + tambahan)
  List<Kriteria> _kriteriaAktif = [];
  bool _loadingKriteria = true;

  /// nilai input sementara untuk form (key: kriteriaId, value: skor 1–5)
  final Map<String, int?> _nilaiInput = {};

  // ===== Warna Konsisten =====
  static const Color bgColor = Color(0xFF020617);
  static const Color surfaceColor = Color(0xFF0F172A);
  static const Color neonBlue = Color(0xFF00F2FF);
  static const Color dropdownListColor = Color(0xFF1E293B);

  // label untuk 5 kriteria default
  final Map<String, Map<int, String>> _defaultLabel = {
    'harga': {
      1: "< Rp 7.000.000",
      2: "Rp 7.000.000 – Rp 10.000.000",
      3: "Rp 10.000.000 – Rp 13.000.000",
      4: "Rp 13.000.000 – Rp 17.000.000",
      5: "> Rp 17.000.000",
    },
    'resolusi': {
      1: "<16 MP",
      2: "16–19 MP",
      3: "20–24 MP",
      4: "25–30 MP",
      5: ">30 MP",
    },
    'video': {
      1: "HD 720p",
      2: "FHD 1080p@30",
      3: "FHD 1080p@60",
      4: "4K @30fps",
      5: "4K @60fps",
    },
    'baterai': {
      1: "<1000 mAh",
      2: "1000–1499 mAh",
      3: "1500–1999 mAh",
      4: "2000–2500 mAh",
      5: ">2500 mAh",
    },
    'berat': {
      1: "<350 gram",
      2: "350–450 gram",
      3: "451–550 gram",
      4: "551–700 gram",
      5: ">700 gram",
    },
  };

  Map<int, String> get _simple15 => const {
    1: "1",
    2: "2",
    3: "3",
    4: "4",
    5: "5",
  };

  @override
  void initState() {
    super.initState();
    _loadKriteria();
  }

  Future<void> _loadKriteria() async {
    final tambahan = await KriteriaStorage.load();
    final semua = [...defaultKriteria, ...tambahan];

    setState(() {
      _kriteriaAktif = semua;
      _loadingKriteria = false;
    });

    _initNilaiInputIfNeeded();
    _syncKameraListWithKriteria();
  }

  void _initNilaiInputIfNeeded() {
    for (final k in _kriteriaAktif) {
      _nilaiInput.putIfAbsent(k.id, () => null);
    }
  }

  /// Jika ada kriteria baru -> tambahkan nilai default ke kamera lama
  /// Jika kriteria dihapus -> buang key tersebut dari kamera lama
  void _syncKameraListWithKriteria() {
    final validIds = _kriteriaAktif.map((e) => e.id).toSet();

    for (final cam in kameraList) {
      // buang yang tidak valid
      cam.nilai.removeWhere((key, _) => !validIds.contains(key));

      // tambah yang baru (default 3 biar netral)
      for (final id in validIds) {
        cam.nilai.putIfAbsent(id, () => 3);
      }
    }
  }

  @override
  void dispose() {
    merkController.dispose();
    super.dispose();
  }

  bool _isFormValid() {
    if (merkController.text.trim().isEmpty) return false;
    for (final k in _kriteriaAktif) {
      if (_nilaiInput[k.id] == null) return false;
    }
    return true;
  }

  void _resetForm() {
    merkController.clear();
    setState(() {
      _nilaiInput.updateAll((key, value) => null);
    });
  }

  Future<void> _openKriteriaPage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KriteriaPage()),
    );

    // KriteriaPage mengembalikan List<Kriteria> saat "Selesai"
    if (result is List<Kriteria>) {
      setState(() {
        _kriteriaAktif = result;
        _initNilaiInputIfNeeded();
      });
      _syncKameraListWithKriteria();
    } else {
      // kalau kamu tidak return list dari page, kita tetap reload dari storage
      await _loadKriteria();
    }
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
          "INPUT DATA KAMERA",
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
      body: _loadingKriteria
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      const Text(
                        "Merk Kamera",
                        style: TextStyle(
                          color: neonBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: merkController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Contoh: Sony A7IV",
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                          ),
                          filled: true,
                          fillColor: surfaceColor,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide(
                              color: neonBlue.withOpacity(0.4),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: const BorderSide(
                              color: neonBlue,
                              width: 2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ✅ DROPDOWN DINAMIS: default + tambahan
                      ..._kriteriaAktif.map((k) {
                        final items = k.isDefault
                            ? (_defaultLabel[k.id] ?? _simple15)
                            : _simple15;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: buildDropdown(
                            k.nama,
                            _nilaiInput[k.id],
                            items,
                            (v) => setState(() => _nilaiInput[k.id] = v),
                          ),
                        );
                      }),

                      const SizedBox(height: 10),

                      SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: neonBlue,
                            foregroundColor: Colors.black,
                            shadowColor: neonBlue.withOpacity(0.5),
                            elevation: 10,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            if (!_isFormValid()) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  backgroundColor: Colors.redAccent,
                                  content: Text(
                                    "Lengkapi semua input dulu",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              );
                              return;
                            }

                            final nilaiFinal = <String, int>{};
                            for (final k in _kriteriaAktif) {
                              nilaiFinal[k.id] = _nilaiInput[k.id]!;
                            }

                            kameraList.add(
                              Kamera(
                                merk: merkController.text.trim(),
                                nilai: nilaiFinal,
                              ),
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: neonBlue,
                                content: Text(
                                  "Kamera berhasil ditambahkan",
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            );

                            _resetForm();
                          },
                          child: const Text(
                            "SIMPAN DATA",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: const Color(0xFFFF0055),
                              side: const BorderSide(
                                color: Color(0xFFFF0055),
                                width: 1.5,
                              ),
                              shadowColor: const Color(0xFFFF0055),
                              elevation: 12,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: const Color(0xFF0F172A),
                                  title: const Text(
                                    "Hapus Data?",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  content: const Text(
                                    "Semua data kamera yang sudah diinput akan hilang.",
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text(
                                        "BATAL",
                                        style: TextStyle(
                                          color: Colors.blueAccent,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          kameraList.clear();
                                        });
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Data berhasil dibersihkan",
                                            ),
                                            backgroundColor: Colors.redAccent,
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        "HAPUS SEMUA",
                                        style: TextStyle(
                                          color: Color(0xFFFF0055),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 20),
                            label: const Text(
                              "RESET SEMUA DATA",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),

                // ✅ FAB Kriteria
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.small(
                    heroTag: 'fabKriteria',
                    backgroundColor: neonBlue,
                    foregroundColor: Colors.black,
                    elevation: 10,
                    onPressed: _openKriteriaPage,
                    child: const Icon(Icons.tune),
                  ),
                ),
              ],
            ),
    );
  }

  Widget buildDropdown(
    String label,
    int? value,
    Map<int, String> items,
    Function(int?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: neonBlue,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<int>(
          value: value,
          isExpanded: true,
          dropdownColor: dropdownListColor,
          borderRadius: BorderRadius.circular(15),
          icon: const Icon(Icons.unfold_more_rounded, color: neonBlue),
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            filled: true,
            fillColor: surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: neonBlue.withOpacity(0.4),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: neonBlue, width: 2),
            ),
          ),
          items: items.entries
              .map(
                (e) => DropdownMenuItem<int>(
                  value: e.key,
                  child: Text(
                    e.value,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
