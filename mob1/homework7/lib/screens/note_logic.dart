import 'package:flutter/material.dart';

import '../data/note_database.dart';
import '../model/note_model.dart';

class NoteLogic extends StatefulWidget {
  const NoteLogic({super.key, required this.database, this.note});
  final NoteDatabase database;
  final NoteModel? note;

  @override
  State<NoteLogic> createState() => _NoteLogicState();
}

class _NoteLogicState extends State<NoteLogic> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _subtitle = TextEditingController(text: widget.note?.subtitle ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final note = NoteModel(
      id: widget.note?.id,
      title: _title.text.trim(),
      subtitle: _subtitle.text.trim(),
    );
    try {
      if (widget.note == null) {
        await widget.database.addNote(note);
      } else {
        final changed = await widget.database.updateNote(note);
        if (changed != 1) throw StateError('Note not found');
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Save note: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось сохранить заметку.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.note == null ? 'Новая заметка' : 'Редактирование'),
    ),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: ListView(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
                validator:
                    (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Введите название'
                            : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _subtitle,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Описание',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(widget.note == null ? 'Добавить' : 'Обновить'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
