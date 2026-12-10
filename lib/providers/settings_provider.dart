import 'package:flutter/foundation.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  bool _isGridView = false;

  bool get isDarkMode => _isDarkMode;
  bool get isGridView => _isGridView;

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void setGridView(bool value) {
    if (_isGridView == value) return;
    _isGridView = value;
    notifyListeners();
  }

  void toggleGridView() {
    _isGridView = !_isGridView;
    notifyListeners();
  }
}
