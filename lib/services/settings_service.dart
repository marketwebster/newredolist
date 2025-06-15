import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService extends ChangeNotifier {
  static const String _dailyStartTimeKey = 'dailyStartTime';
  static const String _weekStartKey = 'weekStart';
  static const String _enablePriorityColorsKey = 'enablePriorityColors';
  static const String _enablePriorityNumbersKey = 'enablePriorityNumbers';
  static const String _colorThemeKey = 'colorTheme';

  static const String _defaultDailyStartTime = '00:00';
  static const String _defaultWeekStart = 'monday';
  static const bool _defaultEnablePriorityColors = true;
  static const bool _defaultEnablePriorityNumbers = true;

  final SharedPreferences _prefs;

  SettingsService(this._prefs);

  String get dailyStartTime =>
      _prefs.getString(_dailyStartTimeKey) ?? _defaultDailyStartTime;

  String get weekStart =>
      _prefs.getString(_weekStartKey) ?? _defaultWeekStart;

  bool get enablePriorityColors =>
      _prefs.getBool(_enablePriorityColorsKey) ?? _defaultEnablePriorityColors;

  bool get enablePriorityNumbers =>
      _prefs.getBool(_enablePriorityNumbersKey) ?? _defaultEnablePriorityNumbers;

  List<Color> get colorThemes => [
    Colors.teal,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.red,
    Colors.orange,
  ];

  Color get colorTheme {
    final colorValue = _prefs.get(_colorThemeKey);
    final defaultColor = Colors.teal;

    if (colorValue is int) {
      return colorThemes.firstWhere(
            (c) => c.value == colorValue,
        orElse: () => defaultColor,
      );
    }

    if (colorValue is String) {
      try {
        String hex = colorValue.startsWith('#') ? colorValue.substring(1) : colorValue;
        if (hex.length == 6) hex = 'FF$hex';
        final intValue = int.parse(hex, radix: 16);
        return colorThemes.firstWhere(
              (c) => c.value == intValue,
          orElse: () => defaultColor,
        );
      } catch (_) {
        final colorMap = {
          'teal': Colors.teal,
          'green': Colors.green,
          'blue': Colors.blue,
          'purple': Colors.purple,
          'red': Colors.red,
          'orange': Colors.orange,
        };
        final color = colorMap[colorValue.toLowerCase()];
        if (color != null) {
          return colorThemes.firstWhere(
                (c) => c.value == color.value,
            orElse: () => defaultColor,
          );
        }
      }
    }

    return defaultColor;
  }

  Future<void> setDailyStartTime(String time) async {
    await _prefs.setString(_dailyStartTimeKey, time);
    notifyListeners();
  }

  Future<void> setWeekStart(String weekStart) async {
    await _prefs.setString(_weekStartKey, weekStart);
    notifyListeners();
  }

  Future<void> setEnablePriorityColors(bool enable) async {
    await _prefs.setBool(_enablePriorityColorsKey, enable);
    notifyListeners();
  }

  Future<void> setEnablePriorityNumbers(bool enable) async {
    await _prefs.setBool(_enablePriorityNumbersKey, enable);
    notifyListeners();
  }

  Future<void> setColorTheme(Color color) async {
    if (colorThemes.contains(color)) {
      await _prefs.setInt(_colorThemeKey, color.value);
      notifyListeners();
    } else {
      debugPrint('Attempted to set invalid color theme: $color');
    }
  }
}
