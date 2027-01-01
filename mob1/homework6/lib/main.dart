import 'package:flutter/material.dart';
import 'package:onboard_flutter/app.dart';
import 'package:onboard_flutter/core/storage/database_factory.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs = OnboardingPreferences(await SharedPreferences.getInstance());
    final db = await openNotes();
    runApp(NotesApp(preferences: prefs, store: db));
  } catch (_) {
    runApp(const MaterialApp(home: StartupError()));
  }
}

class StartupError extends StatelessWidget {
  const StartupError({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
            child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Не удалось открыть хранилище заметок.'),
            const SizedBox(height: 12),
            FilledButton(onPressed: main, child: const Text('Повторить')),
          ]),
        )),
      );
}
