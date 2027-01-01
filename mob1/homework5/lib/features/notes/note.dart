class Note {
  const Note({required this.title, required this.body, this.done = false});
  final String title;
  final String body;
  final bool done;

  Note copyWith({String? title, String? body, bool? done}) => Note(
        title: title ?? this.title,
        body: body ?? this.body,
        done: done ?? this.done,
      );
}
