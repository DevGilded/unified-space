import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  // Constants for storage keys
  static const String _themeModeKey = 'theme_mode';
  static const String _seedColorKey = 'seed_color';
  static const String _fontFamilyKey = 'font_family';
  static const String _textScaleKey = 'text_scale';

  // State variables with defaults
  ThemeMode _themeMode = ThemeMode.system;
  Color _seedColor = const Color(0xFF2680D9); // Default indigo
  String _fontFamily = 'Roboto';
  double _textScale = 1.0;

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  Color get seedColor => _seedColor;
  String get fontFamily => _fontFamily;
  double get textScale => _textScale;

  // Initialize and load saved preferences
  ThemeProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    // Load Theme Mode (0: System, 1: Light, 2: Dark)
    final themeIndex = prefs.getInt(_themeModeKey) ?? 0;
    _themeMode = ThemeMode.values[themeIndex];

    // Load Color
    final colorValue = prefs.getInt(_seedColorKey);
    if (colorValue != null) _seedColor = Color(colorValue);

    // Load Font
    _fontFamily = prefs.getString(_fontFamilyKey) ?? 'Roboto';

    // Load Scale
    _textScale = prefs.getDouble(_textScaleKey) ?? 1.0;

    notifyListeners();
  }

  // --- SETTERS (These update UI instantly AND save to device) ---

  Future<void> toggleThemeMode(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, _themeMode.index);
  }

  Future<void> setThemeColor(Color color) async {
    _seedColor = color;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_seedColorKey, color.toARGB32());
  }

  Future<void> changeFont(String font) async {
    _fontFamily = font;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fontFamilyKey, font);
  }

  Future<void> changeTextScale(double scale) async {
    _textScale = scale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_textScaleKey, scale);
  }
}
