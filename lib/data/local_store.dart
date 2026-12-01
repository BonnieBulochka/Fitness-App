import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Very small JSON key-value store for the PoC.
///
/// Production: replace with drift (SQLite) for offline data plus Supabase for
/// sync. Everything above this class talks to it only through providers, so
/// swapping it does not touch the UI.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  bool has(String key) => _prefs.containsKey(key);

  List<Map<String, dynamic>> readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) => _prefs.setString(key, jsonEncode(value));

  Map<String, dynamic>? readObject(String key) {
    final raw = _prefs.getString(key);
    return raw == null ? null : Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> writeObject(String key, Map<String, dynamic>? value) =>
      value == null ? _prefs.remove(key) : _prefs.setString(key, jsonEncode(value));

  Future<void> clearAll() => _prefs.clear();
}
