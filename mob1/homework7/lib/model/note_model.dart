class NoteModel {
  const NoteModel({this.id, required this.title, required this.subtitle});

  final int? id;
  final String title;
  final String subtitle;

  factory NoteModel.fromJson(Map<String, Object?> json) {
    return NoteModel(
      id: json['id'] as int?,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
    );
  }

  Map<String, Object?> toJson() => {
    if (id != null) 'id': id,
    'title': title,
    'subtitle': subtitle,
  };
}
