import '../models/kriteria.dart';

final List<Kriteria> defaultKriteria = [
  Kriteria(
    id: 'harga',
    nama: 'Harga',
    bobot: 4,
    isBenefit: false,
    isDefault: true,
  ),
  Kriteria(
    id: 'resolusi',
    nama: 'Resolusi Sensor',
    bobot: 5,
    isBenefit: true,
    isDefault: true,
  ),
  Kriteria(
    id: 'video',
    nama: 'Kualitas Video',
    bobot: 3,
    isBenefit: true,
    isDefault: true,
  ),
  Kriteria(
    id: 'baterai',
    nama: 'Kapasitas Baterai',
    bobot: 3,
    isBenefit: true,
    isDefault: true,
  ),
  Kriteria(
    id: 'berat',
    nama: 'Berat Kamera',
    bobot: 2,
    isBenefit: false,
    isDefault: true,
  ),
];
