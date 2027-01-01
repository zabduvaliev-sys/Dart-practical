import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as sqlite;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'note_database.dart';

Future<NoteDatabase> openNotes() async {
  if (kIsWeb) {
    return NoteDatabase.open(databaseFactoryFfiWeb, 'note_app.db');
  }
  final folder = await sqlite.getDatabasesPath();
  return NoteDatabase.open(
      sqlite.databaseFactory, p.join(folder, 'note_app.db'));
}
