import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chattrix/core/theme/app_theme.dart';
import 'package:chattrix/core/theme/theme_provider.dart';
import 'package:chattrix/screens/settings/appearance_settings_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Appearance & Theme Tests', () {
    test('Initial theme defaults to ThemeMode.light when no preference exists', () {
      final notifier = ThemeModeNotifier();
      expect(notifier.state, ThemeMode.light);
    });

    test('ThemeModeNotifier switches and persists themes correctly', () async {
      final notifier = ThemeModeNotifier();
      await notifier.setThemeMode(ThemeMode.dark);
      expect(notifier.state, ThemeMode.dark);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_theme_mode'), 'dark');

      await notifier.setThemeMode(ThemeMode.system);
      expect(notifier.state, ThemeMode.system);
      expect(prefs.getString('app_theme_mode'), 'system');

      await notifier.setThemeMode(ThemeMode.light);
      expect(notifier.state, ThemeMode.light);
      expect(prefs.getString('app_theme_mode'), 'light');
    });

    test('AppTheme defines correct palettes for Light and Dark', () {
      // Light theme verification
      expect(AppTheme.lightTheme.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
      expect(AppTheme.lightTheme.colorScheme.primary, const Color(0xFF6C4DF6));
      expect(AppTheme.lightTheme.colorScheme.surface, const Color(0xFFFFFFFF));
      expect(AppTheme.lightTheme.colorScheme.onSurface, const Color(0xFF111827));

      // Dark theme verification
      expect(AppTheme.darkTheme.scaffoldBackgroundColor, const Color(0xFF0B0F19));
      expect(AppTheme.darkTheme.colorScheme.primary, const Color(0xFF7C5CFF));
      expect(AppTheme.darkTheme.colorScheme.surface, const Color(0xFF121827));
      expect(AppTheme.darkTheme.colorScheme.onSurface, const Color(0xFFF8FAFC));
    });

    testWidgets('AppearanceSettingsScreen renders all 3 theme options and language section', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: AppearanceSettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Light Theme (Default)'), findsOneWidget);
      expect(find.text('Dark Theme'), findsOneWidget);
      expect(find.text('System Default'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('App Language'), findsOneWidget);
      expect(find.text('English (US)'), findsOneWidget);
    });

    testWidgets('Tapping Dark Theme in AppearanceSettingsScreen updates state immediately', (tester) async {
      final container = ProviderContainer();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const AppearanceSettingsScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap on Dark Theme card
      await tester.tap(find.text('Dark Theme'));
      await tester.pumpAndSettle();

      expect(container.read(themeModeProvider), ThemeMode.dark);

      // Tap on System Default card
      await tester.tap(find.text('System Default'));
      await tester.pumpAndSettle();

      expect(container.read(themeModeProvider), ThemeMode.system);

      // Tap on Light Theme card
      await tester.tap(find.text('Light Theme (Default)'));
      await tester.pumpAndSettle();

      expect(container.read(themeModeProvider), ThemeMode.light);
    });
  });
}
