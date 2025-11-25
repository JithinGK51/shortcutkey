import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:personal_assist/providers/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SettingsProvider Tests', () {
    late SettingsProvider provider;

    setUp(() async {
      // Clear shared preferences before each test
      SharedPreferences.setMockInitialValues({});
      provider = SettingsProvider();
      // Wait for async initialization
      await Future.delayed(const Duration(milliseconds: 100));
    });

    tearDown(() async {
      // Clear shared preferences after each test
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    });

    group('Initial State', () {
      test('should have default theme mode', () {
        expect(provider.themeMode, ThemeMode.dark);
      });

      test('should have default accent color index', () {
        expect(provider.accentColorIndex, 0);
      });

      test('should have default reduced motion setting', () {
        expect(provider.reducedMotion, false);
      });

      test('should have default large tap targets setting', () {
        expect(provider.largeTapTargets, false);
      });

      test('should have default haptics enabled', () {
        expect(provider.hapticsEnabled, true);
      });

      test('should correctly identify dark mode', () {
        expect(provider.isDarkMode, true);
      });
    });

    group('Theme Mode', () {
      test('should set theme mode to light', () async {
        await provider.setThemeMode(ThemeMode.light);

        expect(provider.themeMode, ThemeMode.light);
        expect(provider.isDarkMode, false);
      });

      test('should set theme mode to dark', () async {
        await provider.setThemeMode(ThemeMode.dark);

        expect(provider.themeMode, ThemeMode.dark);
        expect(provider.isDarkMode, true);
      });

      test('should set theme mode to system', () async {
        await provider.setThemeMode(ThemeMode.system);

        expect(provider.themeMode, ThemeMode.system);
      });

      test('should persist theme mode', () async {
        await provider.setThemeMode(ThemeMode.light);

        // Create new provider instance to test persistence
        final newProvider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        expect(newProvider.themeMode, ThemeMode.light);
      });
    });

    group('Accent Color', () {
      test('should set accent color index', () async {
        await provider.setAccentColorIndex(2);

        expect(provider.accentColorIndex, 2);
      });

      test('should persist accent color index', () async {
        await provider.setAccentColorIndex(3);

        final newProvider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        expect(newProvider.accentColorIndex, 3);
      });

      test('should handle valid color indices', () async {
        for (int i = 0; i < 6; i++) {
          await provider.setAccentColorIndex(i);
          expect(provider.accentColorIndex, i);
        }
      });
    });

    group('Reduced Motion', () {
      test('should set reduced motion to true', () async {
        await provider.setReducedMotion(true);

        expect(provider.reducedMotion, true);
      });

      test('should set reduced motion to false', () async {
        await provider.setReducedMotion(false);

        expect(provider.reducedMotion, false);
      });

      test('should persist reduced motion setting', () async {
        await provider.setReducedMotion(true);

        final newProvider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        expect(newProvider.reducedMotion, true);
      });
    });

    group('Large Tap Targets', () {
      test('should set large tap targets to true', () async {
        await provider.setLargeTapTargets(true);

        expect(provider.largeTapTargets, true);
      });

      test('should set large tap targets to false', () async {
        await provider.setLargeTapTargets(false);

        expect(provider.largeTapTargets, false);
      });

      test('should persist large tap targets setting', () async {
        await provider.setLargeTapTargets(true);

        final newProvider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        expect(newProvider.largeTapTargets, true);
      });
    });

    group('Haptics', () {
      test('should set haptics enabled to true', () async {
        await provider.setHapticsEnabled(true);

        expect(provider.hapticsEnabled, true);
      });

      test('should set haptics enabled to false', () async {
        await provider.setHapticsEnabled(false);

        expect(provider.hapticsEnabled, false);
      });

      test('should persist haptics setting', () async {
        await provider.setHapticsEnabled(false);

        final newProvider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        expect(newProvider.hapticsEnabled, false);
      });
    });

    group('Settings Persistence', () {
      test('should persist all settings', () async {
        await provider.setThemeMode(ThemeMode.light);
        await provider.setAccentColorIndex(2);
        await provider.setReducedMotion(true);
        await provider.setLargeTapTargets(true);
        await provider.setHapticsEnabled(false);

        final newProvider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        expect(newProvider.themeMode, ThemeMode.light);
        expect(newProvider.accentColorIndex, 2);
        expect(newProvider.reducedMotion, true);
        expect(newProvider.largeTapTargets, true);
        expect(newProvider.hapticsEnabled, false);
      });

      test('should handle missing preferences gracefully', () async {
        // Create provider with empty preferences
        SharedPreferences.setMockInitialValues({});
        final newProvider = SettingsProvider();
        await Future.delayed(const Duration(milliseconds: 100));

        // Should use defaults
        expect(newProvider.themeMode, ThemeMode.dark);
        expect(newProvider.accentColorIndex, 0);
        expect(newProvider.reducedMotion, false);
        expect(newProvider.largeTapTargets, false);
        expect(newProvider.hapticsEnabled, true);
      });
    });

    group('Change Notifier', () {
      test('should notify listeners when theme changes', () async {
        bool notified = false;
        provider.addListener(() {
          notified = true;
        });

        await provider.setThemeMode(ThemeMode.light);

        expect(notified, true);
      });

      test('should notify listeners when accent color changes', () async {
        bool notified = false;
        provider.addListener(() {
          notified = true;
        });

        await provider.setAccentColorIndex(1);

        expect(notified, true);
      });

      test('should notify listeners when settings change', () async {
        int notificationCount = 0;
        provider.addListener(() {
          notificationCount++;
        });

        await provider.setReducedMotion(true);
        await provider.setLargeTapTargets(true);
        await provider.setHapticsEnabled(false);

        expect(notificationCount, 3);
      });
    });
  });
}

