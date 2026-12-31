import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local settings and JSON persistence on top of shared_preferences.
/// Falls back to in-memory values when the platform plugin is unavailable (tests).
class PreferencesService {
  PreferencesService._();
  static final PreferencesService instance = PreferencesService._();

  SharedPreferences? _prefs;
  final Map<String, String> _memory = {};
  bool _tryInit = false;

  Future<SharedPreferences?> _prefsOrNull() async {
    if (_prefs != null) return _prefs;
    if (!_tryInit) {
      _tryInit = true;
      try {
        _prefs = await SharedPreferences.getInstance();
      } catch (_) {
        _prefs = null;
      }
    }
    return _prefs;
  }

  Future<String?> getString(String key) async {
    final prefs = await _prefsOrNull();
    if (prefs != null) return prefs.getString(key);
    return _memory[key];
  }

  Future<void> setString(String key, String value) async {
    final prefs = await _prefsOrNull();
    if (prefs != null) {
      await prefs.setString(key, value);
    } else {
      _memory[key] = value;
    }
  }

  Future<void> remove(String key) async {
    final prefs = await _prefsOrNull();
    if (prefs != null) {
      await prefs.remove(key);
    } else {
      _memory.remove(key);
    }
  }

  Future<void> setBool(String key, bool value) async {
    final prefs = await _prefsOrNull();
    if (prefs != null) {
      await prefs.setBool(key, value);
    } else {
      _memory[key] = value.toString();
    }
  }

  Future<bool?> getBool(String key) async {
    final prefs = await _prefsOrNull();
    if (prefs != null) return prefs.getBool(key);
    final raw = _memory[key];
    if (raw == null) return null;
    return raw == 'true';
  }

  Future<void> clearAll() async {
    _memory.clear();
    final prefs = await _prefsOrNull();
    if (prefs != null) await prefs.clear();
  }

  Future<ThemeMode> loadThemeMode() async {
    final raw = await getString('aquapet.themeMode');
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    await setString('aquapet.themeMode', mode.name);
  }

  Future<bool> loadImperialUnits() async => (await getBool('aquapet.imperialUnits')) ?? false;

  Future<void> saveImperialUnits(bool value) async => setBool('aquapet.imperialUnits', value);

  Future<bool> loadNotificationsEnabled() async => (await getBool('aquapet.notificationsEnabled')) ?? true;

  Future<void> saveNotificationsEnabled(bool value) async => setBool('aquapet.notificationsEnabled', value);
}
