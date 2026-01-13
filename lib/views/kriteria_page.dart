import 'package:flutter/material.dart';
import '../models/kriteria.dart';
import '../data/default_kriteria.dart';
import '../services/kriteria_storage.dart';

class KriteriaPage extends StatefulWidget {
  const KriteriaPage({super.key});

  @override
  State<KriteriaPage> createState() => _KriteriaPageState();
}

class _KriteriaPageState extends State<KriteriaPage> {
  // ===== Tema warna konsisten dengan page lain =====
  static const Color bgColor = Color(0xFF020617);
  static const Color surfaceColor = Color(0xFF0F172A);
  static const Color neonBlue = Color(0xFF00F2FF);
  static const Color dropdownListColor = Color(0xFF1E293B);

  bool _loading = true;
  List<Kriteria> _tambahan = [];

  static const int maxTambahan = 5;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Kriteria> get _semua => [...defaultKriteria, ..._tambahan];

  Future<void> _load() async {
    final loaded = await KriteriaStorage.load();
    setState(() {
      _tambahan = loaded;
      _loading = false;
    });
  }

  Future<void> _save() async => KriteriaStorage.save(_tambahan);

  void _snack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: error ? Colors.redAccent : neonBlue,
        content: Text(
          msg,
          style: TextStyle(color: error ? Colors.white : Colors.black),
        ),
      ),
    );
  }

  Future<void> _tambah() async {
    if (_tambahan.length >= maxTambahan) {
      _snack("Maksimal 5 kriteria tambahan.", error: true);
      return;
    }

    final created = await showDialog<Kriteria>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (_) => _KriteriaFormDialog(
        title: "Tambah Kriteria",
        bgColor: bgColor,
        surfaceColor: surfaceColor,
        neonBlue: neonBlue,
        dropdownListColor: dropdownListColor,
      ),
    );

    if (created == null) return;

    // cek duplikat nama
    final allNames = _semua.map((e) => e.nama.trim().toLowerCase()).toSet();
    if (allNames.contains(created.nama.trim().toLowerCase())) {
      _snack("Nama kriteria sudah ada.", error: true);
      return;
    }

    setState(() => _tambahan.add(created));
    await _save();
    _snack("Kriteria berhasil ditambahkan");
  }

  Future<void> _edit(Kriteria target) async {
    final edited = await showDialog<Kriteria>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (_) => _KriteriaFormDialog(
        title: "Edit Kriteria",
        initial: target,
        bgColor: bgColor,
        surfaceColor: surfaceColor,
        neonBlue: neonBlue,
        dropdownListColor: dropdownListColor,
      ),
    );

    if (edited == null) return;

    // cek duplikat nama (selain dirinya sendiri)
    final names = _semua
        .where((k) => k.id != target.id)
        .map((e) => e.nama.trim().toLowerCase())
        .toSet();

    if (names.contains(edited.nama.trim().toLowerCase())) {
      _snack("Nama kriteria sudah ada.", error: true);
      return;
    }

    setState(() {
      final idx = _tambahan.indexWhere((e) => e.id == target.id);
      if (idx != -1) _tambahan[idx] = edited;
    });

    await _save();
    _snack("Perubahan disimpan");
  }

  Future<void> _hapus(Kriteria target) async {
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (_) => AlertDialog(
        backgroundColor: surfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Hapus kriteria?",
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Kriteria "${target.nama}" akan dihapus.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              "BATAL",
              style: TextStyle(color: Colors.blueAccent),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "HAPUS",
              style: TextStyle(color: Color(0xFFFF0055)),
            ),
          ),
        ],
      ),
    );

    if (ok != true) return;

    setState(() => _tambahan.removeWhere((e) => e.id == target.id));
    await _save();
    _snack("Kriteria dihapus");
  }

  void _done() => Navigator.pop(context, _semua);

  @override
  Widget build(BuildContext context) {
    final sisa = maxTambahan - _tambahan.length;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: bgColor,
        centerTitle: true,
        title: const Text(
          "KELOLA KRITERIA",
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
        actions: [
          TextButton(
            onPressed: _done,
            child: const Text(
              "SELESAI",
              style: TextStyle(
                color: neonBlue,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: neonBlue,
        foregroundColor: Colors.black,
        elevation: 10,
        onPressed: (_tambahan.length >= maxTambahan) ? null : _tambah,
        icon: const Icon(Icons.add),
        label: Text(
          (_tambahan.length >= maxTambahan) ? "LIMIT" : "TAMBAH ($sisa)",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                _sectionTitle("Kriteria Default"),
                const SizedBox(height: 10),
                ...defaultKriteria.map((k) => _kriteriaCardDefault(k)),
                const SizedBox(height: 18),
                _sectionTitle(
                  "Kriteria Tambahan (${_tambahan.length}/$maxTambahan)",
                ),
                const SizedBox(height: 10),
                if (_tambahan.isEmpty)
                  _emptyCard(
                    "Belum ada kriteria tambahan.\nTekan tombol TAMBAH untuk menambahkan.",
                  ),
                ..._tambahan.map((k) => _kriteriaCardEditable(k)),
                const SizedBox(height: 90),
              ],
            ),
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: neonBlue,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        fontSize: 14,
      ),
    );
  }

  Widget _emptyCard(String text) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: neonBlue.withOpacity(0.25)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70, height: 1.4),
      ),
    );
  }

  Widget _kriteriaCardDefault(Kriteria k) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: neonBlue.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock, color: neonBlue, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Bobot: ${k.bobot} • ${k.isBenefit ? 'Benefit' : 'Cost'}",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kriteriaCardEditable(Kriteria k) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: neonBlue.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: neonBlue.withOpacity(0.08),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: neonBlue.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: neonBlue.withOpacity(0.35)),
            ),
            child: const Icon(Icons.tune, color: neonBlue, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Bobot: ${k.bobot} • ${k.isBenefit ? 'Benefit' : 'Cost'}",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _edit(k),
            icon: const Icon(Icons.edit, color: neonBlue),
            tooltip: "Edit",
          ),
          IconButton(
            onPressed: () => _hapus(k),
            icon: const Icon(Icons.delete, color: Color(0xFFFF0055)),
            tooltip: "Hapus",
          ),
        ],
      ),
    );
  }
}

class _KriteriaFormDialog extends StatefulWidget {
  final String title;
  final Kriteria? initial;

  // theme
  final Color bgColor;
  final Color surfaceColor;
  final Color neonBlue;
  final Color dropdownListColor;

  const _KriteriaFormDialog({
    required this.title,
    this.initial,
    required this.bgColor,
    required this.surfaceColor,
    required this.neonBlue,
    required this.dropdownListColor,
  });

  @override
  State<_KriteriaFormDialog> createState() => _KriteriaFormDialogState();
}

class _KriteriaFormDialogState extends State<_KriteriaFormDialog> {
  late final TextEditingController _namaC;
  int _bobot = 3;
  bool _isBenefit = true;

  @override
  void initState() {
    super.initState();
    _namaC = TextEditingController(text: widget.initial?.nama ?? '');
    _bobot = widget.initial?.bobot ?? 3;
    _isBenefit = widget.initial?.isBenefit ?? true;
  }

  @override
  void dispose() {
    _namaC.dispose();
    super.dispose();
  }

  void _submit() {
    final nama = _namaC.text.trim();
    if (nama.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text(
            "Nama kriteria wajib diisi.",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
      return;
    }

    final id =
        widget.initial?.id ?? 'add_${DateTime.now().millisecondsSinceEpoch}';

    final k = Kriteria(
      id: id,
      nama: nama,
      bobot: _bobot,
      isBenefit: _isBenefit,
      isDefault: false,
    );

    Navigator.pop(context, k);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: widget.surfaceColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        widget.title,
        style: TextStyle(
          color: widget.neonBlue,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _namaC,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "Nama Kriteria",
              labelStyle: TextStyle(color: widget.neonBlue.withOpacity(0.8)),
              hintText: "Contoh: Stabilizer",
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.25)),
              filled: true,
              fillColor: widget.bgColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: widget.neonBlue.withOpacity(0.35),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: widget.neonBlue, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<int>(
            value: _bobot,
            dropdownColor: widget.dropdownListColor,
            borderRadius: BorderRadius.circular(14),
            icon: Icon(Icons.unfold_more_rounded, color: widget.neonBlue),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "Bobot (1–5)",
              labelStyle: TextStyle(color: widget.neonBlue.withOpacity(0.8)),
              filled: true,
              fillColor: widget.bgColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: widget.neonBlue.withOpacity(0.35),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: widget.neonBlue, width: 2),
              ),
            ),
            items: [1, 2, 3, 4, 5]
                .map((v) => DropdownMenuItem(value: v, child: Text("$v")))
                .toList(),
            onChanged: (v) => setState(() => _bobot = v ?? 3),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<bool>(
            value: _isBenefit,
            dropdownColor: widget.dropdownListColor,
            borderRadius: BorderRadius.circular(14),
            icon: Icon(Icons.unfold_more_rounded, color: widget.neonBlue),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "Tipe",
              labelStyle: TextStyle(color: widget.neonBlue.withOpacity(0.8)),
              filled: true,
              fillColor: widget.bgColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: widget.neonBlue.withOpacity(0.35),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: widget.neonBlue, width: 2),
              ),
            ),
            items: const [
              DropdownMenuItem(value: true, child: Text("Benefit")),
              DropdownMenuItem(value: false, child: Text("Cost")),
            ],
            onChanged: (v) => setState(() => _isBenefit = v ?? true),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            "BATAL",
            style: TextStyle(color: Colors.blueAccent, letterSpacing: 1.2),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.neonBlue,
            foregroundColor: Colors.black,
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: _submit,
          child: const Text(
            "SIMPAN",
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
      ],
    );
  }
}
