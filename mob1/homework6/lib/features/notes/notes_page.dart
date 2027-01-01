import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/storage/note_database.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';
import 'package:onboard_flutter/features/notes/note.dart';
import 'package:onboard_flutter/features/notes/note_detail_page.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({required this.store, super.key});
  final NoteStore store;
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<Note> _notes = [];
  bool _loading = true;
  bool _busy = false;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _error(String text) {
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _load() async {
    try {
      final data = await widget.store.readAll();
      if (!mounted) return;
      setState(() {
        _notes = data;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
      _error('Не удалось загрузить заметки');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _write(Future<void> Function() action) async {
    if (_busy || _loading) return;
    setState(() => _busy = true);
    try {
      await action();
      await _load();
    } catch (_) {
      _error('Не удалось сохранить изменение. Попробуйте ещё раз.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([Note? note]) async {
    if (_busy) return;
    final edited = await Navigator.of(context).push<Note>(
      MaterialPageRoute(builder: (_) => NoteDetailPage(note: note)),
    );
    if (!mounted || edited == null) return;
    await _write(() async {
      await widget.store.save(edited);
    });
  }

  Future<void> _delete(Note note) async {
    if (_busy) return;
    final yes = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.purple, size: 36),
              title: const Text('Удалить заметку?'),
              content: const Text('Это действие нельзя отменить.'),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Нет')),
                FilledButton(
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text('Да')),
              ],
            ));
    if (!mounted || yes != true) return;
    await _write(() => widget.store.delete(note.id!));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Мои заметки')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: _loading
                ? const CircularProgressIndicator()
                : _loadFailed
                    ? Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text('Не удалось загрузить заметки'),
                        TextButton(
                            onPressed: _load, child: const Text('Повторить')),
                      ])
                    : _notes.isEmpty
                        ? const Text('Пока нет заметок', style: AppText.body)
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 92),
                            itemCount: _notes.length,
                            separatorBuilder: (_, index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, index) {
                              final note = _notes[index];
                              return Card(
                                color: AppColors.halo,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                child: ListTile(
                                  onTap: _busy ? null : () => _edit(note),
                                  leading: Checkbox(
                                    value: note.done,
                                    onChanged: _busy
                                        ? null
                                        : (value) => _write(() async {
                                              await widget.store.save(
                                                  note.copyWith(
                                                      done: value ?? false));
                                            }),
                                  ),
                                  title: Text(note.title,
                                      style: note.done
                                          ? const TextStyle(
                                              decoration:
                                                  TextDecoration.lineThrough)
                                          : null),
                                  subtitle: note.body.isEmpty
                                      ? null
                                      : Text(note.body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis),
                                  trailing: IconButton(
                                    tooltip: 'Удалить заметку',
                                    icon: const Icon(
                                        Icons.delete_outline_rounded),
                                    onPressed:
                                        _busy ? null : () => _delete(note),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Добавить заметку',
          onPressed: _busy || _loading ? null : () => _edit(),
          child: const Icon(Icons.add_rounded),
        ),
      );
}
