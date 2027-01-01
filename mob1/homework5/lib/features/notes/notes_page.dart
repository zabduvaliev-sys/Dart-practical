import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';
import 'package:onboard_flutter/features/notes/note.dart';
import 'package:onboard_flutter/features/notes/note_detail_page.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _notes = <Note>[];

  Future<void> _edit([int? index]) async {
    final note = await Navigator.of(context).push<Note>(
      MaterialPageRoute(
        builder: (_) =>
            NoteDetailPage(note: index == null ? null : _notes[index]),
      ),
    );
    if (!mounted || note == null) return;
    setState(() {
      if (index == null) {
        _notes.add(note);
      } else {
        _notes[index] = note;
      }
    });
  }

  Future<void> _delete(int index) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteDialog(),
    );
    if (!mounted || yes != true) return;
    setState(() => _notes.removeAt(index));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Мои задачи')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: _notes.isEmpty
                ? const Text('Пока нет задач', style: AppText.body)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 92),
                    itemCount: _notes.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final note = _notes[index];
                      return Card(
                        color: AppColors.halo,
                        child: ListTile(
                          onTap: () => _edit(index),
                          leading: Checkbox(
                            value: note.done,
                            onChanged: (value) => setState(
                              () => _notes[index] = note.copyWith(
                                done: value ?? false,
                              ),
                            ),
                          ),
                          title: Text(
                            note.title,
                            style: note.done
                                ? const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                  )
                                : null,
                          ),
                          subtitle: note.body.isEmpty
                              ? null
                              : Text(
                                  note.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                          trailing: IconButton(
                            tooltip: 'Удалить',
                            onPressed: () => _delete(index),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Добавить задачу',
          onPressed: () => _edit(),
          child: const Icon(Icons.add_rounded),
        ),
      );
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog();

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Удалить задачу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      );
}
