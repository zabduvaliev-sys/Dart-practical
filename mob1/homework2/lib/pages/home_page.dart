import '../router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';

import '../models/note.dart';

@RoutePage()
class HomePage extends StatelessWidget {
  HomePage({super.key});

  final List<Note> notes = [
    Note(
      title: 'Изучение Flutter',
      text: 'Сегодня изучаем навигацию и работу с маршрутами.',
      date: DateTime(2026, 12, 11),
    ),
    Note(
      title: 'Планы на неделю',
      text: 'Закончить домашнее задание и повторить Dart.',
      date: DateTime(2026, 12, 10),
    ),
    Note(
      title: 'Покупки',
      text: 'Купить продукты, хлеб, молоко и фрукты.',
      date: DateTime(2026, 12, 9),
    ),
    Note(
      title: 'Рабочие задачи',
      text: 'Подготовить документы и проверить отчёты.',
      date: DateTime(2026, 12, 8),
    ),
    Note(
      title: 'Идеи',
      text: 'Создать приложение для хранения заметок.',
      date: DateTime(2026, 12, 7),
    ),
    Note(
      title: 'Книги',
      text: 'Продолжить чтение новой книги.',
      date: DateTime(2026, 12, 6),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заметки'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];

          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            child: ListTile(
              title: Text(
                note.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${note.date.day}.${note.date.month}.${note.date.year}',
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
             onTap: () {
  context.router.push(
    NoteDetailRoute(note: note),
  );
},
            ),
          );
        },
      ),
    );
  }
}
