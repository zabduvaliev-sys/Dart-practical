import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:onboard_flutter/core/storage/note_database.dart';
import 'package:onboard_flutter/features/notes/note.dart';
import 'package:onboard_flutter/features/notes/note_detail_page.dart';
import 'package:onboard_flutter/features/notes/notes_page.dart';
import 'package:onboard_flutter/features/onboarding/onboarding_page.dart';

class NotesApp extends StatefulWidget {
  const NotesApp({required this.preferences, required this.store, super.key});
  final OnboardingPreferences preferences;
  final NoteStore store;
  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  late final RootStackRouter _router = RootStackRouter.build(routes: [
    NamedRouteDef(
        name: 'StartRoute',
        path: '/',
        initial: true,
        builder: (_, data) => widget.preferences.isCompleted
            ? NotesPage(store: widget.store)
            : OnboardingPage(preferences: widget.preferences)),
    NamedRouteDef(
        name: 'NotesRoute',
        path: '/notes',
        builder: (_, data) => widget.preferences.isCompleted
            ? NotesPage(store: widget.store)
            : OnboardingPage(preferences: widget.preferences)),
    NamedRouteDef(
        name: 'EditNoteRoute',
        path: '/edit',
        builder: (_, data) => NoteDetailPage(note: data.args as Note?)),
  ]);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'NoteApp',
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Manrope',
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple),
          scaffoldBackgroundColor: AppColors.paper,
        ),
        routerConfig: _router.config(),
      );
}
