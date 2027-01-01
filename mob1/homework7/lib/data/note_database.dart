import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../model/note_model.dart';

class NoteDatabase {
  NoteDatabase({DatabaseFactory? factory, String? file})
    : _factory = factory ?? databaseFactory,
      _file = file;

  final DatabaseFactory _factory;
  final String? _file;
  Future<Database>? _database;
  static const _table = 'notes';

  Future<Database> get database async {
    final pending = _database ??= _open();
    try {
      return await pending;
    } catch (_) {
      // A failed initial open must not make all later retries fail forever.
      if (identical(_database, pending)) {
        _database = null;
      }
      rethrow;
    }
  }

  Future<Database> _open() async {
    final file = _file ?? p.join(await _factory.getDatabasesPath(), 'notes.db');
    return _factory.openDatabase(
      file,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate:
            (db, version) => db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            subtitle TEXT NOT NULL
          )
        '''),
      ),
    );
  }

  Future<int> addNote(NoteModel note) async {
    final db = await database;
    return db.insert(_table, {'title': note.title, 'subtitle': note.subtitle});
  }

  Future<List<NoteModel>> getNotes() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'id DESC');
    return rows.map(NoteModel.fromJson).toList();
  }

  Future<int> updateNote(NoteModel note) async {
    if (note.id == null) throw ArgumentError('Note id required');
    final db = await database;
    return db.update(
      _table,
      {'title': note.title, 'subtitle': note.subtitle},
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final pending = _database;
    _database = null;
    if (pending != null) {
      await (await pending).close();
    }
  }
}
