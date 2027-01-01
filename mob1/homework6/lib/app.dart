import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:onboard_flutter/core/storage/note_database.dart';
import 'package:onboard_flutter/features/notes/notes_page.dart';
import 'package:onboard_flutter/features/onboarding/onboarding_page.dart';

class NotesApp extends StatelessWidget {
  const NotesApp({required this.preferences, required this.store, super.key});

  final OnboardingPreferences preferences;
  final NoteStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NoteApp',
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Manrope',
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
          scaffoldBackgroundColor: AppColors.paper,
        ),
        home: preferences.isCompleted
            ? NotesPage(store: store)
            : OnboardingPage(preferences: preferences),
        routes: {
          '/notes': (_) => NotesPage(store: store),
        },
      );
}
