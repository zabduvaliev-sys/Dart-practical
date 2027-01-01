import 'package:auto_route/auto_route.dart';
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
  late final _title = TextEditingController(text: widget.note?.title);
  late final _body = TextEditingController(text: widget.note?.body);
  late final _canSave = ValueNotifier<bool>(_title.text.trim().isNotEmpty);

  @override
  void initState() {
    super.initState();
    _title.addListener(_validate);
  }

  void _validate() => _canSave.value = _title.text.trim().isNotEmpty;

  @override
  void dispose() {
    _title.removeListener(_validate);
    _title.dispose();
    _body.dispose();
    _canSave.dispose();
    super.dispose();
  }

  void _save() {
    if (!_canSave.value) return;
    context.router.maybePop<Note>(
      Note(
          id: widget.note?.id,
          title: _title.text.trim(),
          body: _body.text.trim(),
          done: widget.note?.done ?? false),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(widget.note == null
                ? 'Новая заметка'
                : 'Редактировать заметку')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: ListView(padding: const EdgeInsets.all(24), children: [
              BaseField(label: 'Название', controller: _title),
              const SizedBox(height: 16),
              BaseField(label: 'Описание', controller: _body, multiline: true),
              const SizedBox(height: 24),
              ValueListenableBuilder<bool>(
                valueListenable: _canSave,
                builder: (context, canSave, child) => BaseButton(
                    label: 'Сохранить', onPressed: canSave ? _save : null),
              ),
            ]),
          ),
        ),
      );
}
