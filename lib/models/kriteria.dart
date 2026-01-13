class Kriteria {
  String id;
  String nama;
  int bobot; // 1–5
  bool isBenefit;
  bool isDefault;

  Kriteria({
    required this.id,
    required this.nama,
    required this.bobot,
    required this.isBenefit,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'bobot': bobot,
    'isBenefit': isBenefit,
    'isDefault': isDefault,
  };

  factory Kriteria.fromJson(Map<String, dynamic> json) {
    return Kriteria(
      id: json['id'],
      nama: json['nama'],
      bobot: json['bobot'],
      isBenefit: json['isBenefit'],
      isDefault: json['isDefault'],
    );
  }
}
