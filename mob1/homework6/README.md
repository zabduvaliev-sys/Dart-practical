# Lesson 6 — SQLite: удаление заметок
Продолжение урока №5. Добавлено хранение заметок в SQLite, удаление по идентификатору и диалог подтверждения «Да / Нет» (цвета, скругления и шрифт прежнего дизайна приложения).

## Запуск
Android: `flutter pub get`, затем `flutter run -d <device-id>`.
Chrome: `flutter pub get`, `dart run sqflite_common_ffi_web:setup`, затем `flutter run -d chrome --web-port 8080`.
В браузере используйте один и тот же порт, чтобы хранилище IndexedDB сохранялось между запусками.
`flutter test` проверяет SQLite и основные сценарии.
