import 'package:onboard_flutter/features/notes/note.dart';
import 'package:sqflite/sqflite.dart';

abstract class NoteStore {
  Future<List<Note>> readAll();
  Future<Note> save(Note note);
  Future<void> delete(int id);
}

/// SQLite: запросы параметризованы, редактирование и удаление по первичному ключу.
class NoteDatabase implements NoteStore {
  const NoteDatabase(this._db);
  final Database _db;
  static const table = 'notes';

  static Future<NoteDatabase> open(DatabaseFactory factory, String path) async {
    final db = await factory.openDatabase(path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL CHECK(length(trim(title)) > 0),
            body TEXT NOT NULL,
            done INTEGER NOT NULL DEFAULT 0
          )
        ''');
          },
        ));
    return NoteDatabase(db);
  }

  @override
  Future<List<Note>> readAll() async {
    final rows = await _db.query(table, orderBy: 'id DESC');
    return rows.map(Note.fromMap).toList();
  }

  @override
  Future<Note> save(Note note) async {
    if (note.title.trim().isEmpty) throw ArgumentError('Пустой заголовок');
    if (note.id == null) {
      final id = await _db.insert(table, note.toMap());
      return note.copyWith(id: id);
    }
    final count = await _db
        .update(table, note.toMap(), where: 'id = ?', whereArgs: [note.id]);
    if (count != 1) throw StateError('Заметка не найдена');
    return note;
  }

  @override
  Future<void> delete(int id) async {
    final count = await _db.delete(table, where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Заметка не найдена');
  }

  Future<void> close() async => _db.close();
}
