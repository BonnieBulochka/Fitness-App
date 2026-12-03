import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small JSON key-value store: the app's offline copy of its data.
///
/// Every provider reads and writes through this class, so cloud sync hooks
/// in here: [onChanged] fires after each local write, and the sync engine
/// uses the raw accessors to apply server copies without echoing them back.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  /// Called with the key after every write made by the app.
  void Function(String key)? onChanged;

  bool has(String key) => _prefs.containsKey(key);

  Set<String> get keys => _prefs.getKeys();

  List<Map<String, dynamic>> readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) async {
    await _prefs.setString(key, jsonEncode(value));
    onChanged?.call(key);
  }

  Map<String, dynamic>? readObject(String key) {
    final raw = _prefs.getString(key);
    return raw == null ? null : Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> writeObject(String key, Map<String, dynamic>? value) async {
    if (value == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, jsonEncode(value));
    }
    onChanged?.call(key);
  }

  /// The stored JSON text of a key, if it holds one.
  String? readRaw(String key) {
    final v = _prefs.get(key);
    return v is String ? v : null;
  }

  /// Writes JSON text without notifying [onChanged] (used by sync).
  Future<void> writeRaw(String key, String? json) => json == null ? _prefs.remove(key) : _prefs.setString(key, json);

  Future<void> clearAll() => _prefs.clear();
}
