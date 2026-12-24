import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static const String _darkModeKey = 'dark_mode';
  static const String _lastSearchKey = 'last_search';

  // Menyimpan pilihan tema
  Future<void> saveDarkMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_darkModeKey, isDarkMode);
  }

  // Mengambil pilihan tema
  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_darkModeKey) ?? false;
  }

  // Menyimpan pencarian terakhir
  Future<void> saveLastSearch(String query) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_lastSearchKey, query);
  }

  // Mengambil pencarian terakhir
  Future<String> getLastSearch() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_lastSearchKey) ?? '';
  }

  // Menghapus pencarian terakhir
  Future<void> clearLastSearch() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_lastSearchKey);
  }
}