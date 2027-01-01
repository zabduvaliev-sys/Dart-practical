import 'package:flutter/material.dart';

class OnboardPage extends StatefulWidget {
  const OnboardPage({super.key, required this.onFinish});
  final Future<void> Function() onFinish;

  @override
  State<OnboardPage> createState() => _OnboardPageState();
}

class _OnboardPageState extends State<OnboardPage> {
  final _controller = PageController();
  int _page = 0;
  bool _busy = false;
  static const _titles = [
    'Записывайте идеи',
    'Управляйте заметками',
    'Начните прямо сейчас',
  ];
  static const _descriptions = [
    'Добавляйте важные дела и мысли в одном месте.',
    'Просматривайте, редактируйте и удаляйте заметки.',
    'Ваши записи сохраняются даже после закрытия приложения.',
  ];
  static const _icons = [
    Icons.edit_note_rounded,
    Icons.checklist_rounded,
    Icons.task_alt_rounded,
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onFinish();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed:
                    _busy
                        ? null
                        : () => _controller.animateToPage(
                          2,
                          duration: const Duration(milliseconds: 250),
                          curve: Curves.easeOut,
                        ),
                child: const Text('Пропустить'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _titles.length,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder:
                    (context, index) => Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_icons[index], size: 124, color: colors.primary),
                          const SizedBox(height: 32),
                          Text(
                            _titles[index],
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _descriptions[index],
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < _titles.length; i++)
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: i == _page ? 26 : 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color:
                            i == _page ? colors.primary : colors.outlineVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      _busy
                          ? null
                          : _page == 2
                          ? _finish
                          : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          ),
                  child: Text(_page == 2 ? 'Начать' : 'Далее'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
