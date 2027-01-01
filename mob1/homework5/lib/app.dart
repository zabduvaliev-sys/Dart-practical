import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:onboard_flutter/features/notes/notes_page.dart';
import 'package:onboard_flutter/features/onboarding/onboarding_page.dart';

class NotesApp extends StatelessWidget {
  const NotesApp({required this.preferences, super.key});

  final OnboardingPreferences preferences;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Мои задачи',
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Manrope',
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
          scaffoldBackgroundColor: AppColors.paper,
        ),
        home: preferences.isCompleted
            ? const NotesPage()
            : OnboardingPage(preferences: preferences),
        routes: {
          '/notes': (_) => const NotesPage(),
        },
      );
}
