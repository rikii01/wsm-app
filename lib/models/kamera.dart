class Kamera {
  String merk;

  /// key = kriteria.id, value = skor 1–5
  Map<String, int> nilai;

  Kamera({required this.merk, required this.nilai});
}

List<Kamera> kameraList = [];
