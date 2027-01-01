# Homework 7 — ToDo List
Продолжение учебного проекта Lesson 7. Онбординг и тема в SharedPreferences; список и подробный просмотр, создание, редактирование долгим нажатием и удаление с подтверждением. SQLite хранит записи по ID. Flutter UI, Android + Windows + Web.

## Версия Flutter для проверки
Проверки и web-сборка выполнены на Flutter **3.50.4 / Dart 3.14.4**. Зафиксированные версии пакетов в `pubspec.lock` требуют более новой SDK, чем ранее установленная Flutter 3.44.8. Для воспроизводимой проверки используйте [Flutter SDK 3.50.4 для Windows](https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.50.4-stable.zip), распакованную отдельно (не обновляйте глобальный Flutter других проектов). Выполняйте команды ниже с явным путём к `flutter.bat` и `dart.bat` этой SDK либо добавьте её `bin` в PATH только текущего PowerShell. Сначала проверьте `flutter --version`, затем `flutter pub get --enforce-lockfile`. Если проверка lockfile не проходит, не удаляйте и не обновляйте его автоматически. Для проверки Android и Windows используйте отдельную копию проекта и не переносите в GitHub пользовательскую SQLite-базу.

## Запуск на Windows (Chrome)
В PowerShell из папки проекта:
```powershell
flutter pub get --enforce-lockfile
dart run sqflite_common_ffi_web:setup
flutter run -d web-server --web-hostname localhost --web-port 8088
```
Откройте в **обычном Chrome в одном и том же профиле** `http://localhost:8088`. Для тестирования перезапуска остановите Flutter, запустите ту же команду и снова откройте тот же адрес. Браузер хранит SQLite в IndexedDB отдельно по origin (адрес, порт, протокол) и профилю, поэтому режим инкогнито, другой порт или очистка данных сайта создают отдельное хранилище. `flutter run -d chrome` может запускать временный профиль. Не удаляйте данные сайта при проверке.

В архиве присутствуют платформенные файлы. После изменения версий пакетов повторите setup: он генерирует `web/sqlite3.wasm` и `web/sqflite_sw.js`. Web использует реальную SQLite WASM, а не JSON в SharedPreferences.

## Android
1. В отдельной копии проекта выполните `flutter doctor -v`. Проверьте фактические пути Android SDK и Java (JDK 17 или выше, совместимая с Gradle 8.14). Android Studio → Tools → SDK Manager → SDK Tools → Show Package Details → NDK (Side by side) → установить **28.2.13676358**, если именно эту версию требует Gradle. Например, для стандартной папки SDK:
```powershell
Test-Path "$env:LOCALAPPDATA\Android\Sdk\ndk\28.2.13676358\source.properties"
```
Должно быть True. Если SDK находится в другом месте, используйте путь из doctor. Не создавайте source.properties вручную и не удаляйте исправные NDK.
2. Соберите APK отдельно, без `flutter clean` (оно может удалить заметки Windows):
```powershell
flutter pub get --enforce-lockfile
flutter build apk --debug --no-pub
```
3. Для теста создайте новый виртуальный телефон в Android Studio (Device Manager), не очищайте существующий. Найдите его серийный номер через ADB:
```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb devices -l
```
Подставьте фактический путь SDK и серийный номер нового эмулятора, например:
```powershell
$serial = "emulator-5554"
& $adb -s $serial shell pm path kg.geeks.lesson7_todo
& $adb -s $serial install -t -r build/app/outputs/flutter-apk/app-debug.apk
```
На новом эмуляторе пакет не должен быть установлен до теста. Если используете уже имеющуюся установку, `-r` обновляет её с сохранением данных. При ошибке установки остановитесь: **не удаляйте приложение, не очищайте его данные и не используйте `flutter run` для обхода ошибки** (Flutter при неудачном обновлении может автоматически удалить старую версию). Не запускайте тест на неподтверждённом устройстве. Откройте приложение из меню эмулятора, выполните сценарий проверки ниже, затем остановите приложение и снова откройте его из меню без переустановки.
Android Gradle использует `flutter.ndkVersion`; ошибка NDK не требует изменения версий Gradle или Kotlin.

## Windows (desktop)
Установите Visual Studio (не VS Code), workload Desktop development with C++, затем:
```powershell
flutter doctor -v
flutter pub get --enforce-lockfile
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
