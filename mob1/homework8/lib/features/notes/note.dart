class Note {
  const Note(
      {this.id, required this.title, required this.body, this.done = false});

  final int? id;
  final String title;
  final String body;
  final bool done;

  Note copyWith({int? id, String? title, String? body, bool? done}) => Note(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        done: done ?? this.done,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'body': body,
        'done': done ? 1 : 0,
      };

  factory Note.fromMap(Map<String, Object?> map) => Note(
        id: map['id'] as int,
        title: map['title'] as String,
        body: map['body'] as String,
        done: map['done'] == 1,
      );
}
