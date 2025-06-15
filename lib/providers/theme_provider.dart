import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class ThemeProvider with ChangeNotifier {
  final SettingsService _settingsService;
  Color _colorTheme;

  ThemeProvider(this._settingsService) : _colorTheme = _settingsService.colorTheme;

  Color get primaryColor => _colorTheme;

  Color get colorTheme => _colorTheme;

  void setColorTheme(Color newColor) async {
    if (_settingsService.colorThemes.contains(newColor)) {
      _colorTheme = newColor;
      await _settingsService.setColorTheme(newColor);
      notifyListeners();
    }
  }
}