import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class JsonStore {
  static const _key = 'go_up_db';

  static Map<String, dynamic>? _cache;
  static Future<Map<String, dynamic>>? _loadFuture;

  static Future<Map<String, dynamic>> _load() async {
    if (_cache != null) return _cache!;
    if (_loadFuture != null) return _loadFuture!;

    _loadFuture = _loadFromPrefs();
    final data = await _loadFuture!;
    _cache = data;
    _loadFuture = null;
    return data;
  }

  static Future<Map<String, dynamic>> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  static Future<void> _save(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data));
    _cache = data;
  }

  /// Clears the in-memory cache. Useful for tests and after bulk data changes.
  static void clearCache() {
    _cache = null;
    _loadFuture = null;
  }

  static Future<Map<String, dynamic>?> get(String collection, dynamic id) async {
    final data = await _load();
    final coll = data[collection] as Map<String, dynamic>?;
    return coll?[id.toString()] as Map<String, dynamic>?;
  }

  static Future<List<Map<String, dynamic>>> getAll(String collection) async {
    final data = await _load();
    final coll = data[collection] as Map<String, dynamic>?;
    if (coll == null) return [];
    return coll.values.cast<Map<String, dynamic>>().toList();
  }

  static Future<void> put(String collection, dynamic id, Map<String, dynamic> item) async {
    final data = await _load();
    data[collection] ??= <String, dynamic>{};
    (data[collection] as Map<String, dynamic>)[id.toString()] = item;
    await _save(data);
  }

  static Future<void> putAll(String collection, List<Map<String, dynamic>> items, String Function(Map<String, dynamic>) idFn) async {
    final data = await _load();
    final coll = <String, dynamic>{};
    for (final item in items) {
      coll[idFn(item)] = item;
    }
    data[collection] = coll;
    await _save(data);
  }

  static Future<void> delete(String collection, dynamic id) async {
    final data = await _load();
    final coll = data[collection] as Map<String, dynamic>?;
    coll?.remove(id.toString());
    await _save(data);
  }

  static Future<void> deleteAll(String collection) async {
    final data = await _load();
    data.remove(collection);
    await _save(data);
  }

  static Future<int> count(String collection) async {
    final data = await _load();
    final coll = data[collection] as Map<String, dynamic>?;
    return coll?.length ?? 0;
  }
}
