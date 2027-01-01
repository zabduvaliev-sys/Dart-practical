import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'note_database.dart';

/// Web uses actual SQLite WASM; the database lives in IndexedDB for the origin.
Future<NoteDatabase> createNoteDatabase() async =>
    NoteDatabase(factory: databaseFactoryFfiWeb, file: 'notes.db');
