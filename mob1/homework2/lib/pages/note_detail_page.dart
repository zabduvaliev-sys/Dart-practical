
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';

import '../models/note.dart';

@RoutePage()
class NoteDetailPage extends StatelessWidget {
  final Note note;

  NoteDetailPage({
    super.key,
    required this.note,
  });

  final ValueNotifier<bool> isPinned = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Заметка'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              '${note.date.day}.${note.date.month}.${note.date.year}',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const Divider(height: 30),

            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  note.text,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.5,
                  ),
                ),
              ),
            ),

            Center(
              child: ValueListenableBuilder<bool>(
                valueListenable: isPinned,
                builder: (context, pinned, child) {
                  return ElevatedButton.icon(
                    onPressed: () {
                      isPinned.value = !isPinned.value;
                    },
                    icon: Icon(
                      pinned
                          ? Icons.push_pin
                          : Icons.push_pin_outlined,
                    ),
                    label: Text(
                      pinned ? 'Закреплено' : 'Закрепить',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 14,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
