import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/base_button.dart';
import 'package:onboard_flutter/core/ui/base_field.dart';
import 'package:onboard_flutter/features/notes/note.dart';

class NoteDetailPage extends StatefulWidget {
  const NoteDetailPage({this.note, super.key});
  final Note? note;

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.note?.title);
  late final _body = TextEditingController(text: widget.note?.body);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      Note(
        title: _title.text.trim(),
        body: _body.text.trim(),
        done: widget.note?.done ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(widget.note == null ? 'Новая задача' : 'Задача'),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  BaseField(
                    label: 'Название',
                    controller: _title,
                    validator: (value) => (value ?? '').trim().isEmpty
                        ? 'Введите название'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  BaseField(
                      label: 'Описание', controller: _body, multiline: true),
                  const SizedBox(height: 24),
                  BaseButton(label: 'Сохранить', onPressed: _save),
                ],
              ),
            ),
          ),
        ),
      );
}
