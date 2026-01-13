import '../models/kamera.dart';
import '../models/kriteria.dart';

class WSMService {
  static List<Map<String, dynamic>> hitungWSM(
    List<Kamera> alternatif,
    List<Kriteria> semuaKriteria,
  ) {
    if (alternatif.isEmpty) return [];
    if (semuaKriteria.isEmpty) return [];

    // 1) Normalisasi bobot (sesuai Excel: w / sum(w))
    final double sumBobot = semuaKriteria.fold(0.0, (sum, k) => sum + k.bobot);

    // safety
    final double denomBobot = sumBobot == 0 ? 1 : sumBobot;

    // 2) cari max/min setiap kriteria dari skor 1–5
    final Map<String, int> maxVal = {};
    final Map<String, int> minVal = {};

    for (final k in semuaKriteria) {
      final values = alternatif.map((a) => a.nilai[k.id] ?? 1).toList();

      maxVal[k.id] = values.reduce((a, b) => a > b ? a : b);
      minVal[k.id] = values.reduce((a, b) => a < b ? a : b);
    }

    // 3) hitung S_i = Σ(r_ij * w_norm)
    final hasil = <Map<String, dynamic>>[];

    for (final a in alternatif) {
      double total = 0.0;

      for (final k in semuaKriteria) {
        final int v = a.nilai[k.id] ?? 1;

        final int maxK = maxVal[k.id] ?? 1;
        final int minK = minVal[k.id] ?? 1;

        final double r = k.isBenefit
            ? (maxK == 0 ? 0.0 : v / maxK) // BENEFIT: x/max
            : (v == 0 ? 0.0 : minK / v); // COST: min/x

        final double wNorm = k.bobot / denomBobot;

        total += r * wNorm;
      }

      hasil.add({'merk': a.merk, 'nilai': total});
    }

    hasil.sort(
      (a, b) => (b['nilai'] as double).compareTo(a['nilai'] as double),
    );
    return hasil;
  }
}
