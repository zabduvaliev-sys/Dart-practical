import 'package:shared_preferences/shared_preferences.dart';

/// Хранит флаг завершения онбординга между запусками приложения.
class OnboardingPreferences {
  const OnboardingPreferences(this._preferences);

  static const key = 'onboarding_completed';
  final SharedPreferences _preferences;

  bool get isCompleted => _preferences.getBool(key) ?? false;

  Future<void> markCompleted() async {
    final saved = await _preferences.setBool(key, true);
    if (!saved) {
      throw StateError('Не удалось сохранить онбординг');
    }
  }
}
