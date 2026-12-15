import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppThemeColor {
  const AppThemeColor(this.name, this.color);
  final String name;
  final Color color;
}

class SettingsRepository extends ChangeNotifier {
  static const _modeKey = 'settings_theme_mode';
  static const _colorKey = 'settings_theme_color';

  static const colors = [
    AppThemeColor('Indigo', Colors.indigo),
    AppThemeColor('Teal', Colors.teal),
    AppThemeColor('Green', Colors.green),
    AppThemeColor('Orange', Colors.deepOrange),
    AppThemeColor('Pink', Colors.pink),
    AppThemeColor('Purple', Colors.deepPurple),
  ];

  ThemeMode _mode = ThemeMode.system;
  int _colorIndex = 0;

  ThemeMode get themeMode => _mode;
  AppThemeColor get themeColor => colors[_colorIndex];
  int get colorIndex => _colorIndex;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final mode = prefs.getString(_modeKey);
    _mode = ThemeMode.values.firstWhere((m) => m.name == mode, orElse: () => ThemeMode.system);
    _colorIndex = (prefs.getInt(_colorKey) ?? 0).clamp(0, colors.length - 1);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_modeKey, mode.name);
  }

  Future<void> setColorIndex(int index) async {
    _colorIndex = index.clamp(0, colors.length - 1);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_colorKey, _colorIndex);
  }
}
