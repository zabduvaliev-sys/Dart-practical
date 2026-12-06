import 'package:calculator_homework/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const first = Key('first');
  const second = Key('second');
  const result = Key('result');

  Future<void> fill(WidgetTester tester, String a, String b) async {
    await tester.enterText(find.byKey(first), a);
    await tester.enterText(find.byKey(second), b);
  }

  Future<void> press(WidgetTester tester, Operation operation) async {
    final button = find.byKey(ValueKey(operation));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  String answer(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(result)).data!;

  testWidgets('four operations from the assignment', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    expect(find.text('Калькулятор'), findsOneWidget);
    expect(answer(tester), '—');
    await fill(tester, '10', '5');
    const expected = {
      Operation.add: '15',
      Operation.subtract: '5',
      Operation.multiply: '50',
      Operation.divide: '2',
    };
    for (final entry in expected.entries) {
      await press(tester, entry.key);
      expect(answer(tester), entry.value);
    }
  });

  testWidgets('empty fields, invalid input and division by zero', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await press(tester, Operation.add);
    expect(find.text('Введите оба числа.'), findsOneWidget);
    await fill(tester, '10', '');
    await press(tester, Operation.add);
    expect(find.text('Введите оба числа.'), findsOneWidget);
    await fill(tester, 'abc', '5');
    await press(tester, Operation.multiply);
    expect(find.text('Введите корректные числа.'), findsOneWidget);
    expect(find.byKey(result), findsNothing);
    await fill(tester, 'NaN', '5');
    await press(tester, Operation.add);
    expect(find.text('Введите корректные числа.'), findsOneWidget);
    await fill(tester, '10', '0');
    await press(tester, Operation.divide);
    expect(find.text('На ноль делить нельзя.'), findsOneWidget);
    await fill(tester, '10', '4');
    await press(tester, Operation.divide);
    expect(answer(tester), '2.5');
  });

  testWidgets('signed decimals and overflow', (tester) async {
    await tester.pumpWidget(const CalculatorApp());
    await fill(tester, ' −1,5 ', '2.25');
    await press(tester, Operation.add);
    expect(answer(tester), '0.75');
    await fill(tester, '1e308', '10');
    await press(tester, Operation.multiply);
    expect(find.text('Результат слишком большой.'), findsOneWidget);
  });

  testWidgets('compact screen and working back button', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const CalculatorApp());
    await fill(tester, '10', '5');
    await press(tester, Operation.add);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Открыть калькулятор'));
    await tester.pumpAndSettle();
    expect(find.text('Калькулятор'), findsOneWidget);
  });
}
