import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lesson7_todo/application.dart';
import 'package:lesson7_todo/data/note_database.dart';
import 'package:lesson7_todo/data/preferences.dart';
import 'package:lesson7_todo/model/note_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class MemoryNotes extends NoteDatabase {
  MemoryNotes() : super(factory: databaseFactoryFfi);
  final List<NoteModel> _rows = [];
  int _nextId = 1;
  @override
  Future<List<NoteModel>> getNotes() async => _rows.reversed.toList();
  @override
  Future<int> addNote(NoteModel note) async {
    final id = _nextId++;
    _rows.add(NoteModel(id: id, title: note.title, subtitle: note.subtitle));
    return id;
  }

  @override
  Future<int> updateNote(NoteModel note) async {
    final i = _rows.indexWhere((row) => row.id == note.id);
    if (i == -1) return 0;
    _rows[i] = note;
    return 1;
  }

  @override
  Future<int> deleteNote(int id) async {
    final previous = _rows.length;
    _rows.removeWhere((row) => row.id == id);
    return previous - _rows.length;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'complete onboarding, create, edit, cancel deletion and confirm',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await Preferences.init();
      final database = MemoryNotes();
      await tester.pumpWidget(
        Application(preferences: prefs, database: database),
      );
      await tester.tap(find.text('Пропустить'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Начать'));
      await tester.pumpAndSettle();
      expect(prefs.onboardSeen, true);
      expect(find.text('ToDo List'), findsOneWidget);
      await tester.tap(find.byTooltip('Добавить заметку'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Покупки');
      await tester.enterText(find.byType(TextFormField).at(1), 'Хлеб');
      await tester.tap(find.text('Добавить'));
      await tester.pumpAndSettle();
      expect(find.text('Покупки'), findsOneWidget);
      await tester.longPress(find.text('Покупки'));
      await tester.pumpAndSettle();
      expect(find.text('Хлеб'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(0), 'Список');
      await tester.tap(find.text('Обновить'));
      await tester.pumpAndSettle();
      expect(find.text('Список'), findsOneWidget);
      await tester.tap(find.text('Список'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Удалить заметку'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Отмена'));
      await tester.pumpAndSettle();
      expect(find.text('Список'), findsOneWidget);
      await tester.tap(find.byTooltip('Удалить заметку'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      expect(find.text('Заметок пока нет. Нажмите +'), findsOneWidget);
    },
  );
}
