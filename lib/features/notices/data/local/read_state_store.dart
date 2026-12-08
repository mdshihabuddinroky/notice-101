import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ReadStateStore {
  const ReadStateStore(this._prefs);

  static const _key = 'notice_read_flags';
  final SharedPreferences _prefs;

  Map<String, bool> load() {
    try {
      final decoded = jsonDecode(_prefs.getString(_key) ?? '{}');
      if (decoded is! Map) return {};
      return {
        for (final e in decoded.entries)
          if (e.value is bool) e.key.toString(): e.value as bool,
      };
    } catch (_) {
      return {};
    }
  }

  /// False when the flags could not be stored.
  Future<bool> save(Map<String, bool> flags) async {
    try {
      return await _prefs.setString(_key, jsonEncode(flags));
    } catch (_) {
      return false;
    }
  }
}
