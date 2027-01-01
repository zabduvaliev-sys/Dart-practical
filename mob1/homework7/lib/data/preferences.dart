import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  Preferences(this._prefs);
  final SharedPreferences _prefs;
  static const _onboardKey = 'onboard_seen';
  static const _themeKey = 'dark_theme';

  static Future<Preferences> init() async =>
      Preferences(await SharedPreferences.getInstance());

  bool get onboardSeen => _prefs.getBool(_onboardKey) ?? false;
  bool get darkTheme => _prefs.getBool(_themeKey) ?? false;
  Future<bool> setOnboardSeen() => _prefs.setBool(_onboardKey, true);
  Future<bool> setDarkTheme(bool value) => _prefs.setBool(_themeKey, value);
}
