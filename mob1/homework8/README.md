# Lesson 8 — NoteApp
Итоговый проект: PageView/индикатор, SharedPreferences (онбординг только при первом запуске), SQLite (CRUD), переходы между экранами через auto_route, весь объект Note передаётся при редактировании, кнопка сохранения управляется ValueNotifier<bool>. SQLite вынесена в NoteDatabase; ошибки перехватываются.

Android:
```sh
flutter pub get
flutter run -d <device-id>
```
Chrome:
```sh
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome --web-port 8080
```
Веб-версия использует SQLite WebAssembly и IndexedDB. Важно сохранять одинаковый порт; файлы sqlite3.wasm и sqflite_sw.js генерируются командой setup.
```sh
flutter test
flutter analyze --no-fatal-infos
```
Ручная проверка: пройти онбординг, создать заметку, отредактировать заголовок, полностью перезапустить приложение. Изменённая заметка сохраняется. Диалог удаления «Нет» оставляет запись, «Да» удаляет её из базы.
Визуальный стиль сохранён из приложения прошлых уроков (Manrope, фиолетовый и оранжевый, скругления); в тексте задания ссылка на Figma указана без адреса.
