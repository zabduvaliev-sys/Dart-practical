
import 'package:flutter/material.dart';

class AgreementPage extends StatelessWidget {
  const AgreementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            // Верхняя панель
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const Expanded(
                    child: Text(
                      'Пользовательское соглашение',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Прокручиваемый текст
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: const Text(
                  '''
ПОЛЬЗОВАТЕЛЬСКОЕ СОГЛАШЕНИЕ

1. Общие положения

Настоящее пользовательское соглашение регулирует условия использования приложения.

Используя приложение, пользователь подтверждает, что ознакомился с условиями настоящего соглашения.

2. Регистрация

Для использования приложения пользователь указывает свой номер мобильного телефона.

Пользователь обязуется предоставлять достоверную информацию.

3. Права и обязанности пользователя

Пользователь обязуется использовать приложение законным способом, не нарушать права других пользователей и не передавать свои данные третьим лицам.

4. Персональные данные

Приложение может использовать номер телефона для идентификации пользователя и предоставления услуг.

5. Безопасность

Пользователь самостоятельно несёт ответственность за сохранность доступа к своему номеру телефона.

6. Заключительные положения

Начиная использовать приложение, пользователь подтверждает согласие с условиями настоящего соглашения.
                  ''',
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

            // Кнопка всегда внизу
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF174C3C),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Принять',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
