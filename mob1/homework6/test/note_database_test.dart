import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:onboard_flutter/core/storage/note_database.dart';
import 'package:onboard_flutter/features/notes/note.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('SQLite: создание, редактирование по id, повторное открытие и удаление',
      () async {
    final dir = await Directory.systemTemp.createTemp('note_app_test');
    final path = p.join(dir.path, 'notes.db');
    var db = await NoteDatabase.open(databaseFactoryFfiNoIsolate, path);
    try {
      final a = await db.save(const Note(title: 'Первая', body: 'Текст'));
      final b =
          await db.save(const Note(title: 'Первая', body: 'Другая строка'));
      expect(a.id, isNot(b.id));
      await db.save(a.copyWith(title: 'Изменённая', done: true));
      await db.close();
      db = await NoteDatabase.open(databaseFactoryFfiNoIsolate, path);
      expect(
          (await db.readAll()).map((n) => n.title), ['Первая', 'Изменённая']);
      expect((await db.readAll()).last.done, isTrue);
      await db.delete(b.id!);
      await db.close();
      db = await NoteDatabase.open(databaseFactoryFfiNoIsolate, path);
      final notes = await db.readAll();
      expect(notes.single.id, a.id);
      expect(notes.single.title, 'Изменённая');
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
