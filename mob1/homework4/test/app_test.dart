import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onboard_flutter/app.dart';

void main() {
  testWidgets('Далее, свайп и Начать заменяют экран', (tester) async {
    await tester.pumpWidget(const NotesApp());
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
  });

  testWidgets('Пропуск, создание, отметка и удаление задачи', (tester) async {
    await tester.pumpWidget(const NotesApp());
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
