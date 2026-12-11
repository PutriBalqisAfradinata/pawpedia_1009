import 'package:flutter/foundation.dart';

import '../services/prefs_service.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider({
    PrefsService? prefsService,
    bool autoLoad = true,
  }) : _prefsService = prefsService ?? const PrefsService() {
    if (autoLoad) {
      loadSettings();
    }
  }

  final PrefsService _prefsService;

  bool _isDarkMode = false;
  bool _isGridView = false;
  bool _isLoaded = false;

  bool get isDarkMode => _isDarkMode;
  bool get isGridView => _isGridView;
  bool get isLoaded => _isLoaded;

  Future<void> loadSettings() async {
    try {
      _isDarkMode = await _prefsService.loadDarkMode();
      _isGridView = await _prefsService.loadGridView();
    } catch (_) {
      // Gunakan nilai default jika platform belum siap (mis. pada environment tertentu).
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    try {
      await _prefsService.saveDarkMode(value);
    } catch (_) {}
  }

  Future<void> setGridView(bool value) async {
    if (_isGridView == value) return;
    _isGridView = value;
    notifyListeners();
    try {
      await _prefsService.saveGridView(value);
    } catch (_) {}
  }

  Future<void> toggleGridView() async {
    await setGridView(!_isGridView);
  }
}
