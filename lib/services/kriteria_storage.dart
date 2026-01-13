import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/kriteria.dart';

class KriteriaStorage {
  static const _key = 'kriteria_tambahan';

  static Future<List<Kriteria>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    if (jsonStr == null) return [];

    final List decoded = jsonDecode(jsonStr);
    return decoded.map((e) => Kriteria.fromJson(e)).toList();
  }

  static Future<void> save(List<Kriteria> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_key, encoded);
  }
}
