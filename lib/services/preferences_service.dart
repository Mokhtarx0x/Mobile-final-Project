import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists user preferences (Dark Mode) using [SharedPreferences] and
/// notifies the root [MaterialApp] whenever settings change.
class PreferencesService extends ChangeNotifier {
  PreferencesService(this._prefs);

  static const String _darkModeKey = 'is_dark_mode';

  final SharedPreferences _prefs;

  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? false;

  ThemeMode get themeMode => isDarkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDarkMode(bool enabled) async {
    if (enabled == isDarkMode) return;
    await _prefs.setBool(_darkModeKey, enabled);
    notifyListeners();
  }
}
