import 'package:flutter/material.dart';

import '../data/note_database.dart';
import '../model/note_model.dart';
import 'note_detail.dart';
import 'note_logic.dart';

class NotePage extends StatefulWidget {
  const NotePage({
    super.key,
    required this.database,
    required this.onToggleTheme,
    required this.dark,
  });
  final NoteDatabase database;
  final Future<void> Function() onToggleTheme;
  final bool dark;

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  List<NoteModel> _notes = [];
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final notes = await widget.database.getNotes();
      if (mounted) {
        setState(() {
          _notes = notes;
          _loading = false;
        });
      }
    } catch (error) {
      debugPrint('Read notes: $error');
      if (mounted) {
        setState(() {
          _error = error;
          _loading = false;
        });
      }
    }
  }

  Future<void> _edit([NoteModel? note]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteLogic(database: widget.database, note: note),
      ),
    );
    if (changed == true && mounted) await _loadNotes();
  }

  Future<void> _details(NoteModel note) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NoteDetail(database: widget.database, note: note),
      ),
    );
    if (changed == true && mounted) await _loadNotes();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('ToDo List'),
      actions: [
        IconButton(
          tooltip: 'Изменить тему',
          onPressed: widget.onToggleTheme,
          icon: Icon(
            widget.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      tooltip: 'Добавить заметку',
      onPressed: () => _edit(),
      child: const Icon(Icons.add),
    ),
    body:
        _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Не удалось загрузить заметки.'),
                  TextButton(
                    onPressed: _loadNotes,
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            )
            : _notes.isEmpty
            ? const Center(child: Text('Заметок пока нет. Нажмите +'))
            : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: _notes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final note = _notes[i];
                return Card(
                  key: ValueKey(note.id),
                  child: ListTile(
                    title: Text(
                      note.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      note.subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _details(note),
                    onLongPress: () => _edit(note),
                  ),
                );
              },
            ),
  );
}
