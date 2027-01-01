import 'package:flutter/material.dart';

import 'application.dart';
import 'data/database_factory_native.dart'
    if (dart.library.js_interop) 'data/database_factory_web.dart';
import 'data/preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final preferences = await Preferences.init();
    final database = await createNoteDatabase();
    runApp(Application(preferences: preferences, database: database));
  } catch (error) {
    debugPrint('Startup error: $error');
    runApp(const MaterialApp(home: StartupError()));
  }
}

class StartupError extends StatelessWidget {
  const StartupError({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Не удалось открыть хранилище.'),
          FilledButton(onPressed: main, child: const Text('Повторить')),
        ],
      ),
    ),
  );
}
