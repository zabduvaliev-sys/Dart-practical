import 'package:flutter/widgets.dart';
import 'package:onboard_flutter/app.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Дожидаемся чтения флага до первого кадра, чтобы не показывать
  // OnBoard даже на мгновение при повторном запуске.
  final preferences = await SharedPreferences.getInstance();
  runApp(NotesApp(preferences: OnboardingPreferences(preferences)));
}
