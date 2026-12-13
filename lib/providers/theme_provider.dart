import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._preferences)
    : _isDark = _preferences.getBool(_key) ?? false;

  static const _key = 'is_dark';
  final SharedPreferences _preferences;
  bool _isDark;
  bool get sortByName => _preferences.getBool('collection_sort_name') ?? false;
  Future<bool> setSortByName(bool value) async {
    try {
      final success = await _preferences.setBool('collection_sort_name', value);
      notifyListeners();
      return success;
    } catch (_) {
      return false;
    }
  }

  bool get grid => _preferences.getBool('catalog_grid') ?? true;

  Future<bool> setGrid(bool value) async {
    if (_saving) return false;
    _saving = true;
    notifyListeners();
    try {
      return await _preferences.setBool('catalog_grid', value);
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  bool _saving = false;

  bool get isDark => _isDark;
  bool get saving => _saving;
  ThemeMode get mode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<bool> setDark(bool value) async {
    if (_isDark == value) return true;
    if (_saving) return false;
    _saving = true;
    notifyListeners();
    try {
      if (!await _preferences.setBool(_key, value)) return false;
      _isDark = value;
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
