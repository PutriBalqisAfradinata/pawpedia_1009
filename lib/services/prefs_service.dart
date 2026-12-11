import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  const PrefsService();

  static const String keyDarkMode = 'is_dark_mode';
  static const String keyGridView = 'is_grid_view';

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyDarkMode) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyDarkMode, value);
  }

  Future<bool> loadGridView() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyGridView) ?? false;
  }

  Future<void> saveGridView(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyGridView, value);
  }
}
