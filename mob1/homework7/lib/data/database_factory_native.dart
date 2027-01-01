import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as mobile;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as desktop;

import 'note_database.dart';

/// Mobile uses the native plugin; Windows/Linux use SQLite FFI.
Future<NoteDatabase> createNoteDatabase() async {
  if (Platform.isWindows || Platform.isLinux) {
    desktop.sqfliteFfiInit();
    final factory = desktop.databaseFactoryFfi;
    final path = p.join(await factory.getDatabasesPath(), 'notes.db');
    return NoteDatabase(factory: factory, file: path);
  }
  return NoteDatabase(factory: mobile.databaseFactory);
}
