import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:onboard_flutter/core/ui/app_styles.dart';
import 'package:onboard_flutter/core/storage/onboarding_preferences.dart';
import 'package:onboard_flutter/core/ui/base_button.dart';
import 'package:onboard_flutter/features/onboarding/onboarding_slide.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({required this.preferences, super.key});

  final OnboardingPreferences preferences;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _slides = [
    OnboardingSlideData(
      'Все задачи в одном месте',
      'Записывай дела и держи важное под рукой.',
      Icons.format_list_bulleted_rounded,
    ),
    OnboardingSlideData(
      'Отмечай выполненное',
      'Закрывай задачи и следи за своим прогрессом.',
      Icons.task_alt_rounded,
    ),
    OnboardingSlideData(
      'Начинай планировать',
      'Распредели дела по дням и начни с самого важного.',
      Icons.calendar_month_rounded,
    ),
  ];
  final _controller = PageController();
  int _index = 0;
  bool _moving = false;
  bool _finishing = false;
  bool get _isLast => _index == _slides.length - 1;

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    try {
      // Сохраняем true до перехода, иначе быстрый перезапуск может
      // снова открыть OnBoard.
      await widget.preferences.markCompleted();
    } catch (_) {
      if (!mounted) return;
      _finishing = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Не удалось сохранить. Попробуйте ещё раз.')),
      );
      return;
    }
    if (!mounted) return;
    context.router.replaceAll([const NamedRoute('NotesRoute')]);
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _animateTo(_index + 1, const Duration(milliseconds: 260));
    }
  }

  void _skip() =>
      _animateTo(_slides.length - 1, const Duration(milliseconds: 500));

  Future<void> _animateTo(int page, Duration duration) async {
    if (_moving || _finishing || !_controller.hasClients) return;
    _moving = true;
    try {
      await _controller.animateToPage(
        page,
        duration: duration,
        curve: Curves.easeOut,
      );
    } finally {
      _moving = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.lavender,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 16, right: 24),
                    child: SizedBox(
                      height: 48,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _isLast
                            ? null
                            : TextButton(
                                onPressed: _skip,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.purple,
                                  backgroundColor: AppColors.paper,
                                  textStyle: AppText.label,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text('Пропустить'),
                              ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _slides.length,
                      itemBuilder: (context, index) =>
                          OnboardingSlide(data: _slides[index]),
                      onPageChanged: (index) => setState(() => _index = index),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      children: [
                        Semantics(
                          label: 'Страница ${_index + 1} из ${_slides.length}',
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_slides.length, (index) {
                              final active = _index == index;
                              return AnimatedContainer(
                                key: ValueKey('indicator-$index'),
                                duration: const Duration(milliseconds: 200),
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                width: active ? 22 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.purple
                                      : AppColors.purple.withAlpha(72),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 24),
                        BaseButton(
                          label: _isLast ? 'Начать' : 'Далее',
                          onPressed: _next,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
