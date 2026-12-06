import 'package:flutter/material.dart';

void main() => runApp(const CalculatorApp());

const _lavender = Color(0xFFDDCDF4);
const _lightPurple = Color(0xFFE8DCFA);
const _resultBackground = Color(0xFFF0E7FB);
const _purple = Color(0xFF7846B3);
const _deepPurple = Color(0xFF521689);
const _labelColor = Color(0xFF645F78);

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Калькулятор',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _purple),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: _lavender,
          foregroundColor: Color(0xFF180C26),
          scrolledUnderElevation: 0,
          elevation: 0,
        ),
      ),
      initialRoute: '/calculator',
      routes: {
        '/': (context) => Scaffold(
          appBar: AppBar(title: const Text('Контрольная работа')),
          body: Center(
            child: FilledButton(
              onPressed: () => Navigator.pushNamed(context, '/calculator'),
              child: const Text('Открыть калькулятор'),
            ),
          ),
        ),
        '/calculator': (context) => const CalculatorPage(),
      },
    );
  }
}

enum Operation {
  add('+', 'Сложение'),
  subtract('−', 'Вычитание'),
  multiply('×', 'Умножение'),
  divide('÷', 'Деление');

  const Operation(this.symbol, this.label);
  final String symbol;
  final String label;
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  Operation? _active = Operation.add;
  double? _result;
  String? _error;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  double? _parse(String value) =>
      double.tryParse(value.replaceAll(',', '.').replaceAll('−', '-'));

  void _calculate(Operation operation) {
    FocusScope.of(context).unfocus();
    final firstText = _first.text.trim();
    final secondText = _second.text.trim();
    final first = _parse(firstText);
    final second = _parse(secondText);
    double? result;
    String? error;
    if (firstText.isEmpty || secondText.isEmpty) {
      error = 'Введите оба числа.';
    } else if (first == null ||
        second == null ||
        !first.isFinite ||
        !second.isFinite) {
      error = 'Введите корректные числа.';
    } else if (operation == Operation.divide && second == 0) {
      error = 'На ноль делить нельзя.';
    } else {
      final value = switch (operation) {
        Operation.add => first + second,
        Operation.subtract => first - second,
        Operation.multiply => first * second,
        Operation.divide => first / second,
      };
      if (value.isFinite) {
        result = value;
      } else {
        error = 'Результат слишком большой.';
      }
    }
    setState(() {
      _active = operation;
      _result = result;
      _error = error;
    });
  }

  String _format(double value) {
    if (value == 0) return '0';
    final parts = value.toStringAsPrecision(12).split('e');
    final mantissa = parts.first.contains('.')
        ? parts.first
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '')
        : parts.first;
    return parts.length == 1 ? mantissa : '${mantissa}e${parts[1]}';
  }

  Widget _field(String label, TextEditingController controller, Key key) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: Color(0xFF838096)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 6),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, color: _labelColor),
          ),
        ),
        TextField(
          key: key,
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(
            signed: true,
            decimal: true,
          ),
          textInputAction: controller == _first
              ? TextInputAction.next
              : TextInputAction.done,
          style: const TextStyle(fontSize: 20),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: border,
            enabledBorder: border,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Калькулятор',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 32, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _field('Первое число', _first, const Key('first')),
                          const SizedBox(height: 20),
                          _field('Второе число', _second, const Key('second')),
                          const SizedBox(height: 34),
                          Row(
                            children: [
                              for (final operation in Operation.values) ...[
                                if (operation.index > 0)
                                  const SizedBox(width: 10),
                                Expanded(
                                  child: SizedBox(
                                    height: 62,
                                    child: Tooltip(
                                      message: operation.label,
                                      child: FilledButton(
                                        key: ValueKey(operation),
                                        style: FilledButton.styleFrom(
                                          minimumSize: Size.zero,
                                          padding: EdgeInsets.zero,
                                          backgroundColor: _active == operation
                                              ? _purple
                                              : _lightPurple,
                                          foregroundColor: _active == operation
                                              ? Colors.white
                                              : _deepPurple,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        onPressed: () => _calculate(operation),
                                        child: Text(
                                          operation.symbol,
                                          style: const TextStyle(
                                            fontSize: 42,
                                            height: 1,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 100),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _resultBackground,
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Результат',
                              style: TextStyle(
                                fontSize: 16,
                                color: _labelColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Color(0xFF9B2339),
                                  ),
                                ),
                              )
                            else
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _result == null ? '—' : _format(_result!),
                                  key: const Key('result'),
                                  style: const TextStyle(
                                    color: _deepPurple,
                                    fontSize: 50,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
