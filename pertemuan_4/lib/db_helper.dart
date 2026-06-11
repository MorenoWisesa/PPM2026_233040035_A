import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart' show Catatan;

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static const _kCatatan = 'catatan_list';

  Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  Future<void> insert(Catatan c) async {
    final list = await getAll();
    final baru = Catatan(
      id: DateTime.now().millisecondsSinceEpoch,
      judul: c.judul,
      isi: c.isi,
      kategori: c.kategori,
      dibuatPada: c.dibuatPada,
    );
    list.add(baru);
    await _simpanList(list);
  }

  Future<List<Catatan>> getAll() async {
    final prefs = await _prefs;
    final jsonStr = prefs.getString(_kCatatan);
    if (jsonStr == null) return [];
    final List decoded = jsonDecode(jsonStr);
    final list = decoded
        .map((e) => Catatan.fromMap(Map<String, Object?>.from(e)))
        .toList();
    list.sort((a, b) => b.dibuatPada.compareTo(a.dibuatPada));
    return list;
  }

  Future<void> update(Catatan c) async {
    final list = await getAll();
    final idx = list.indexWhere((e) => e.id == c.id);
    if (idx != -1) list[idx] = c;
    await _simpanList(list);
  }

  Future<void> delete(int id) async {
    final list = await getAll();
    list.removeWhere((e) => e.id == id);
    await _simpanList(list);
  }

  Future<void> _simpanList(List<Catatan> list) async {
    final prefs = await _prefs;
    final jsonStr = jsonEncode(list.map((e) => e.toMap()).toList());
    await prefs.setString(_kCatatan, jsonStr);
  }
}