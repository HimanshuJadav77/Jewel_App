import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferenceService {
  SharedPreferences? _prefs;

  SharedPreferenceService._();

  static final SharedPreferenceService _instance = SharedPreferenceService._();
  factory SharedPreferenceService() {
    return _instance;
  }

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Save String
  Future<void> saveString(String key, String value) async {
    if (_prefs == null) await init();
    await _prefs?.setString(key, value);
  }

  // Get String
  Future<String?> getString(String key, {String? defaultValue}) async {
    if (_prefs == null) await init();
    return _prefs?.getString(key) ?? defaultValue;
  }

  // Save Int
  Future<void> setInt(String key, int value) async {
    if (_prefs == null) await init();
    await _prefs?.setInt(key, value);
  }

  // Get Int
  Future<int?> getInt(String key, {int? defaultValue}) async {
    if (_prefs == null) await init();
    return _prefs?.getInt(key) ?? defaultValue;
  }

  // Save Bool
  Future<void> setBool(String key, bool value) async {
    if (_prefs == null) await init();
    await _prefs?.setBool(key, value);
  }

  // Get Bool
  Future<bool?> getBool(String key, {bool? defaultValue}) async {
    if (_prefs == null) await init();
    return _prefs?.getBool(key) ?? defaultValue;
  }

  // Remove Key
  Future<void> remove(String key) async {
    if (_prefs == null) await init();
    await _prefs?.remove(key);
  }

  // Clear all
  Future<void> clear() async {
    if (_prefs == null) await init();
    await _prefs?.clear();
  }
}
