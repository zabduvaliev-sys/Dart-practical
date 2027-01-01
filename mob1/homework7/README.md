# Homework 7 — ToDo List
Продолжение учебного проекта Lesson 7. Онбординг и тема в SharedPreferences; список и подробный просмотр, создание, редактирование долгим нажатием и удаление с подтверждением. SQLite хранит записи по ID. Flutter UI, Android + Windows + Web.

## Запуск на Windows (Chrome)
В PowerShell из папки проекта:
```powershell
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d web-server --web-hostname localhost --web-port 8088
```
Откройте в **обычном Chrome в одном и том же профиле** `http://localhost:8088`. Для тестирования перезапуска остановите Flutter, запустите ту же команду и снова откройте тот же адрес. Браузер хранит SQLite в IndexedDB отдельно по origin (адрес, порт, протокол) и профилю, поэтому режим инкогнито, другой порт или очистка данных сайта создают отдельное хранилище. `flutter run -d chrome` может запускать временный профиль. Не удаляйте данные сайта при проверке.

В архиве присутствуют платформенные файлы. После изменения версий пакетов повторите setup: он генерирует `web/sqlite3.wasm` и `web/sqflite_sw.js`. Web использует реальную SQLite WASM, а не JSON в SharedPreferences.

## Android
1. Android Studio → Tools → SDK Manager → SDK Tools → Show Package Details → NDK (Side by side) → выбрать **28.2.13676358**, если именно эту версию требует Gradle. Если сборка требует другую версию, установить её. После завершения проверьте наличие:
```powershell
Test-Path "$env:LOCALAPPDATA\Android\Sdk\ndk\28.2.13676358\source.properties"
```
Должно быть True. Не создавайте source.properties вручную и не удаляйте исправные NDK.
2. Из папки проекта, без `flutter clean` (оно может удалить заметки Windows):
```powershell
flutter pub get
flutter devices
flutter run -d emulator-5554
```
Если номер эмулятора отличается, используйте указанный в `flutter devices`. Android Gradle использует `flutter.ndkVersion`, а не произвольную версию. Если Flutter предложит обновить платформенные файлы под вашу версию SDK, сделайте резервную копию и используйте `flutter create --platforms=android,windows,web .`.

## Windows (desktop)
Установите Visual Studio (не VS Code), workload Desktop development with C++, затем:
```powershell
flutter doctor -v
flutter pub get
flutter run -d windows
```
Windows использует sqflite_common_ffi. Android использует нативный sqflite.

**Важно:** в старой/текущей версии Windows база `notes.db` по умолчанию находится в `.dart_tool/sqflite_common_ffi/databases` относительно рабочей папки. Команда `flutter clean` удаляет `.dart_tool`. Перед очисткой закройте приложение и сохраните всю папку `databases` с файлами SQLite и их sidecars вне проекта. Для проверки Android используйте отдельную копию проекта; сначала попробуйте переустановить требуемый NDK без очистки. Не публикуйте базу с заметками на GitHub.

## Проверка
```sh
flutter analyze
flutter test
flutter build web
```
Сценарий: пройти онбординг → включить тёмную тему → создать заметку → долгим нажатием изменить её → открыть подробно → закрыть приложение → запустить повторно. Тема и заметка сохраняются. При удалении «Отмена» не меняет данные, «Удалить» удаляет только выбранный ID. Тесты проверяют реальную SQLite на диске с закрытием и повторным открытием, настройки и UI.

Материалы: запись Lesson 7 Mob01 — https://www.youtube.com/watch?v=UbXhaf0xCfw
