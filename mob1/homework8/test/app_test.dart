import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onboard_flutter/app.dart';
import 'package:onboard_flutter/core/storage/note_database.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:onboard_flutter/features/notes/note.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNoteStore implements NoteStore {
  final notes = <Note>[];
  int next = 1;
  @override
  Future<List<Note>> readAll() async => List.of(notes);
  @override
  Future<Note> save(Note note) async {
    if (note.id == null) {
      final saved = note.copyWith(id: next++);
      notes.add(saved);
      return saved;
    }
    notes[notes.indexWhere((n) => n.id == note.id)] = note;
    return note;
  }

  @override
  Future<void> delete(int id) async => notes.removeWhere((n) => n.id == id);
}

Future<NotesApp> app(FakeNoteStore store) async => NotesApp(
    preferences: OnboardingPreferences(await SharedPreferences.getInstance()),
    store: store);

void main() {
  testWidgets('Онбординг только один раз', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = FakeNoteStore();
    await tester.pumpWidget(await app(store));
    await tester.pumpAndSettle();
    expect(find.text('Все задачи в одном месте'), findsOneWidget);
    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    expect(find.text('Мои заметки'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(await app(store));
    await tester.pumpAndSettle();
    expect(find.text('Мои заметки'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('Создание, изменение, Нет/Да при удалении', (tester) async {
    SharedPreferences.setMockInitialValues({OnboardingPreferences.key: true});
    final store = FakeNoteStore();
    await tester.pumpWidget(await app(store));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить заметку'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Сохранить'))
            .onPressed,
        isNull);
    await tester.enterText(find.byType(TextFormField).first, 'Моя заметка');
    await tester.enterText(find.byType(TextFormField).last, 'Описание');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Моя заметка'), findsOneWidget);
    await tester.tap(find.text('Моя заметка'));
    await tester.pumpAndSettle();
    expect(find.text('Моя заметка'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Изменено');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(store.notes.single.title, 'Изменено');
    expect(store.notes.single.id, 1);
    await tester.tap(find.byTooltip('Удалить заметку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Нет'));
    await tester.pumpAndSettle();
    expect(find.text('Изменено'), findsOneWidget);
    await tester.tap(find.byTooltip('Удалить заметку'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Да'));
    await tester.pumpAndSettle();
    expect(find.text('Пока нет заметок'), findsOneWidget);
  });
}
