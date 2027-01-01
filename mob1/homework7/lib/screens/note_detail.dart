import 'package:flutter/material.dart';
import '../data/note_database.dart';
import '../model/note_model.dart';

class NoteDetail extends StatefulWidget {
  const NoteDetail({super.key, required this.database, required this.note});
  final NoteDatabase database;
  final NoteModel note;

  @override
  State<NoteDetail> createState() => _NoteDetailState();
}

class _NoteDetailState extends State<NoteDetail> {
  bool _busy = false;

  Future<void> _remove() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Удалить заметку?'),
            content: Text('«${widget.note.title}» будет удалена.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Отмена'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Удалить'),
              ),
            ],
          ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      final id = widget.note.id;
      if (id == null) throw StateError('Note id required');
      if (await widget.database.deleteNote(id) != 1) {
        throw StateError('Note not found');
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Delete note: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось удалить заметку.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Заметка'),
      actions: [
        IconButton(
          tooltip: 'Удалить заметку',
          onPressed: _busy ? null : _remove,
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          widget.note.title,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        Text(
          widget.note.subtitle,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        Text(
          'ID: ${widget.note.id}',
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    ),
  );
}
