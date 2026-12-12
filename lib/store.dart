/// Persistence for bookmarks, reading progress and the last document opened.
library;

import 'package:shared_preferences/shared_preferences.dart';

abstract class KeyValueStore {
  Future<Map<String, String>> readAll();
  Future<void> put(String key, String value);
  Future<void> remove(String key);
}

/// In-memory store, used by tests and as a fallback when the platform store
/// is unavailable.
class MemoryStore implements KeyValueStore {
  MemoryStore([Map<String, String>? initial]) : _data = <String, String>{...?initial};

  final Map<String, String> _data;

  @override
  Future<Map<String, String>> readAll() async => Map<String, String>.from(_data);

  @override
  Future<void> put(String key, String value) async => _data[key] = value;

  @override
  Future<void> remove(String key) async => _data.remove(key);
}

/// Shared preferences backed store. Any platform failure is swallowed: losing
/// a bookmark must never break reading.
class PrefsStore implements KeyValueStore {
  static const String _prefix = 'dostor.';

  @override
  Future<Map<String, String>> readAll() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final Map<String, String> out = <String, String>{};
      for (final String key in prefs.getKeys()) {
        if (!key.startsWith(_prefix)) continue;
        final String? value = prefs.getString(key);
        if (value != null) out[key.substring(_prefix.length)] = value;
      }
      return out;
    } catch (_) {
      return <String, String>{};
    }
  }

  @override
  Future<void> put(String key, String value) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_prefix$key', value);
    } catch (_) {
      // Ignored on purpose.
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove('$_prefix$key');
    } catch (_) {
      // Ignored on purpose.
    }
  }
}
