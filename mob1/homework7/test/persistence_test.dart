import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson7_todo/application.dart';
import 'package:lesson7_todo/data/note_database.dart';
import 'package:lesson7_todo/data/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  testWidgets('Full UI and SQLite on disk survive restart', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final dir = Directory.systemTemp.createTempSync('lesson7_persistence_');
    final file = '${dir.path}/notes.db';
    var prefs = await Preferences.init();
    var db = NoteDatabase(factory: databaseFactoryFfiNoIsolate, file: file);

    Future<void> settle() async {
      for (var i = 0; i < 4; i++) {
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
      }
      await tester.pumpAndSettle();
    }

    Future<void> mount() async {
      await tester.pumpWidget(Application(preferences: prefs, database: db));
      await settle();
    }

    Future<void> tapText(String value) async {
      await tester.tap(find.text(value).first);
      await settle();
    }

    try {
      await mount();
      expect(find.text('Записывайте идеи'), findsOneWidget);
      await tapText('Пропустить');
      await tapText('Начать');
      expect(prefs.onboardSeen, isTrue);

      await tester.tap(find.byTooltip('Изменить тему'));
      await settle();
      expect(prefs.darkTheme, isTrue);

      await tester.tap(find.byTooltip('Добавить заметку'));
      await settle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'До перезапуска',
      );
      await tester.enterText(find.byType(TextFormField).last, 'SQLite');
      await tapText('Добавить');
      expect(find.text('До перезапуска'), findsOneWidget);
      await tester.longPress(find.text('До перезапуска'));
      await settle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Изменённая запись',
      );
      await tapText('Обновить');
      expect(find.text('Изменённая запись'), findsOneWidget);

      // The widget tree and real SQLite connection are both destroyed.
      await tester.pumpWidget(const SizedBox.shrink());
      await settle();
      await tester.runAsync(() => db.close());
      final saved = await SharedPreferences.getInstance();
      await saved.reload();
      prefs = await Preferences.init();
      db = NoteDatabase(factory: databaseFactoryFfiNoIsolate, file: file);
      await mount();
      expect(find.text('Изменённая запись'), findsOneWidget);
      expect(find.text('SQLite'), findsOneWidget);
      expect(find.byType(PageView), findsNothing);
      expect(prefs.darkTheme, isTrue);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      await tapText('Изменённая запись');
      expect(find.text('Заметка'), findsOneWidget);
      await tester.tap(find.byTooltip('Удалить заметку'));
      await settle();
      await tapText('Отмена');
      expect(find.text('Изменённая запись'), findsOneWidget);
      await tester.tap(find.byTooltip('Удалить заметку'));
      await settle();
      await tapText('Удалить');
      expect(find.text('Заметок пока нет. Нажмите +'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await settle();
      await tester.runAsync(() => db.close());
      db = NoteDatabase(factory: databaseFactoryFfiNoIsolate, file: file);
      final rows = await tester.runAsync(() => db.getNotes());
      expect(rows, isEmpty);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
    }
  });
}
