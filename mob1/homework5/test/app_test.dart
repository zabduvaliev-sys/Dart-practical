import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onboard_flutter/app.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<NotesApp> createApp() async {
  final prefs = await SharedPreferences.getInstance();
  return NotesApp(preferences: OnboardingPreferences(prefs));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Далее, свайп и Начать заменяют экран', (tester) async {
    await tester.pumpWidget(await createApp());
    expect(find.text('Все задачи в одном месте'), findsOneWidget);
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    expect(find.text('Отмечай выполненное'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Начинай планировать'), findsOneWidget);
    expect(find.text('Пропустить'), findsNothing);
    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    expect(find.text('Мои задачи'), findsOneWidget);
    final context = tester.element(find.text('Мои задачи'));
    expect(Navigator.of(context).canPop(), isFalse);
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    expect(prefs.getBool(OnboardingPreferences.key), isTrue);

    // Уничтожаем дерево приложения и запускаем новое с тем же хранилищем.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(await createApp());
    await tester.pumpAndSettle();
    expect(find.text('Мои задачи'), findsOneWidget);
    expect(find.text('Все задачи в одном месте'), findsNothing);
  });

  testWidgets('При наличии флага сразу открываются задачи', (tester) async {
    SharedPreferences.setMockInitialValues({OnboardingPreferences.key: true});
    await tester.pumpWidget(await createApp());
    expect(find.text('Мои задачи'), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('Незавершенный онбординг не записывает флаг', (tester) async {
    await tester.pumpWidget(await createApp());
    await tester.tap(find.text('Далее'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(OnboardingPreferences.key), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(await createApp());
    await tester.pumpAndSettle();
    expect(find.text('Все задачи в одном месте'), findsOneWidget);
  });

  testWidgets('Пропуск, создание, отметка и удаление задачи', (tester) async {
    await tester.pumpWidget(await createApp());
    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();
    expect(find.text('Начинай планировать'), findsOneWidget);
    expect(find.text('Мои задачи'), findsNothing);
    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Добавить задачу'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Введите название'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Домашняя работа');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();
    expect(find.text('Домашняя работа'), findsOneWidget);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.tap(find.byTooltip('Удалить'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Удалить'));
    await tester.pumpAndSettle();
    expect(find.text('Пока нет задач'), findsOneWidget);
  });
}
