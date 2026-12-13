import 'package:flutter/material.dart';
import 'package:geeg_flutter/theme/theme.dart';

class ThemeProvider with ChangeNotifier {
  ThemeData _themeData = lightMode;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeData get themeData => _themeData;
  ThemeMode get themeMode => _themeMode;

  set themeData(ThemeData themeData) {
    _themeData = themeData;
    notifyListeners();
  }

  void setThemeData(ThemeMode newThemeMode) {
    _themeMode = newThemeMode;

    if (newThemeMode == ThemeMode.light) {
      _themeData = lightMode;
    } else if (newThemeMode == ThemeMode.dark) {
      _themeData = darkMode;
    } else {
      
      final Brightness platformBrightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      _themeData = platformBrightness == Brightness.dark ? darkMode : lightMode;
    }

    notifyListeners();
  }
}