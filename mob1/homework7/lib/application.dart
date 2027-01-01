import 'package:flutter/material.dart';
import 'data/note_database.dart';
import 'data/preferences.dart';
import 'screens/note_page.dart';
import 'screens/onboard_page.dart';

class Application extends StatefulWidget {
  const Application({
    super.key,
    required this.preferences,
    required this.database,
  });
  final Preferences preferences;
  final NoteDatabase database;

  @override
  State<Application> createState() => _ApplicationState();
}

class _ApplicationState extends State<Application> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late bool _onboardSeen = widget.preferences.onboardSeen;
  late bool _dark = widget.preferences.darkTheme;

  Future<void> _finishOnboard() async {
    try {
      final saved = await widget.preferences.setOnboardSeen();
      if (!saved) throw StateError('Could not save onboarding');
      if (mounted) setState(() => _onboardSeen = true);
    } catch (error) {
      debugPrint('Save onboarding: $error');
      if (mounted) {
        _messenger.currentState?.showSnackBar(
          const SnackBar(
            content: Text('Не удалось сохранить онбординг. Повторите.'),
          ),
        );
      }
    }
  }

  Future<void> _toggleTheme() async {
    final next = !_dark;
    try {
      final saved = await widget.preferences.setDarkTheme(next);
      if (!saved) throw StateError('Could not save theme');
      if (mounted) setState(() => _dark = next);
    } catch (error) {
      debugPrint('Save theme: $error');
      if (mounted) {
        _messenger.currentState?.showSnackBar(
          const SnackBar(
            content: Text('Не удалось сохранить тему. Повторите.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    scaffoldMessengerKey: _messenger,
    title: 'ToDo List',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff5c68d9),
      useMaterial3: true,
    ),
    darkTheme: ThemeData(
      colorSchemeSeed: const Color(0xff5c68d9),
      brightness: Brightness.dark,
      useMaterial3: true,
    ),
    themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
    home:
        _onboardSeen
            ? NotePage(
              database: widget.database,
              onToggleTheme: _toggleTheme,
              dark: _dark,
            )
            : OnboardPage(onFinish: _finishOnboard),
  );
}
