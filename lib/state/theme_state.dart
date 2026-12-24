import 'package:flutter/material.dart';

import '../storage/settings_storage.dart';
import '../utils/app_colors.dart';

class ThemeState extends ChangeNotifier {
  final SettingsStorage _settingsStorage = SettingsStorage();

  bool _isDarkMode = false;
  bool _isLoaded = false;

  bool get isDarkMode => _isDarkMode;
  bool get isLoaded => _isLoaded;

  ThemeMode get themeMode {
    return _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  }

  // Mengambil tema yang tersimpan
  Future<void> loadTheme() async {
    _isDarkMode = await _settingsStorage.getDarkMode();
    _isLoaded = true;
    notifyListeners();
  }

  // Mengubah dan menyimpan tema
  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    await _settingsStorage.saveDarkMode(value);
  }

  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF121826),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1C2638),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
    );
  }
}