import 'package:flutter_test/flutter_test.dart';
import 'package:lesson7_todo/data/note_database.dart';
import 'package:lesson7_todo/model/note_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('SQLite create, read, update and delete by id', () async {
    final database = NoteDatabase(
      factory: databaseFactoryFfi,
      file: inMemoryDatabasePath,
    );
    addTearDown(database.close);
    final firstId = await database.addNote(
      const NoteModel(title: 'first', subtitle: 'original'),
    );
    final secondId = await database.addNote(
      const NoteModel(title: 'second', subtitle: 'keep'),
    );
    expect(firstId, isNot(secondId));
    expect((await database.getNotes()).map((note) => note.id), [
      secondId,
      firstId,
    ]);
    expect(
      await database.updateNote(
        NoteModel(id: firstId, title: 'changed', subtitle: 'new'),
      ),
      1,
    );
    expect(
      (await database.getNotes())
          .singleWhere((note) => note.id == firstId)
          .title,
      'changed',
    );
    expect(await database.deleteNote(firstId), 1);
    expect((await database.getNotes()).single.id, secondId);
    expect(await database.deleteNote(firstId), 0);
  });
}
