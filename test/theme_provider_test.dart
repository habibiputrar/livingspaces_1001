import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:living_spaces_1001/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to light and restores a saved dark preference', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final theme = ThemeProvider(preferences);
    addTearDown(theme.dispose);
    expect(theme.mode, ThemeMode.light);

    expect(await theme.setDark(true), isTrue);
    expect(await theme.setGrid(false), isTrue);
    await preferences.reload();
    final restored = ThemeProvider(preferences);
    addTearDown(restored.dispose);
    expect(restored.mode, ThemeMode.dark);
    expect(restored.grid, isFalse);
    expect(preferences.getBool('is_dark'), isTrue);
  });
}
