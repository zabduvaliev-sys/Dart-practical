import 'package:flutter_test/flutter_test.dart';
import 'package:lesson7_todo/data/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('onboarding and theme are saved as bool values', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await Preferences.init();
    expect(first.onboardSeen, false);
    expect(first.darkTheme, false);
    expect(await first.setOnboardSeen(), true);
    expect(await first.setDarkTheme(true), true);
    final second = await Preferences.init();
    expect(second.onboardSeen, true);
    expect(second.darkTheme, true);
  });
}
