import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:personal_assist/main.dart';
import 'package:personal_assist/providers/shortcut_provider.dart';
import 'package:personal_assist/providers/settings_provider.dart';
import 'package:personal_assist/models/shortcut_key.dart';
import 'package:personal_assist/services/database_service.dart';
import 'package:personal_assist/services/storage_service.dart';

class MockPathProvider extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/test/documents';
  }
}

void main() {
  // Initialize FFI for testing
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    PathProviderPlatform.instance = MockPathProvider();
  });

  group('Integration Tests - Shortcut Flow', () {
    late DatabaseService databaseService;
    late StorageService storageService;

    setUp(() {
      databaseService = DatabaseService();
      storageService = StorageService();
    });

    tearDown(() async {
      try {
        final db = await databaseService.database;
        await db.delete('shortcuts');
        await db.delete('images');
        await db.delete('search_index');
        // Wait for async operations to complete
        await Future.delayed(const Duration(milliseconds: 100));
      } catch (e) {
        // Ignore cleanup errors
      }
    });

    testWidgets('should create, search, and delete shortcut', (WidgetTester tester) async {
      // Setup
      final shortcutProvider = ShortcutProvider();
      final settingsProvider = SettingsProvider();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: shortcutProvider),
            ChangeNotifierProvider.value(value: settingsProvider),
          ],
          child: const MyApp(),
        ),
      );

      await tester.pump(); // Don't use pumpAndSettle to avoid timeout
      await tester.pump(const Duration(milliseconds: 500));

      // Step 1: Create a shortcut
      final newShortcut = ShortcutKey(
        title: 'Save File',
        shortcut: 'Ctrl+S',
        descriptionChunks: ['Saves the current file'],
        tags: ['file', 'save'],
      );

      await shortcutProvider.addShortcut(newShortcut);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify shortcut was created
      expect(shortcutProvider.allShortcuts.length, 1);
      expect(shortcutProvider.allShortcuts.first.title, 'Save File');

      // Step 2: Search for the shortcut
      await shortcutProvider.searchShortcuts('Save');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(shortcutProvider.shortcuts.length, 1);
      expect(shortcutProvider.shortcuts.first.title, 'Save File');

      // Step 3: Update the shortcut
      final updated = newShortcut.copyWith(
        title: 'Save File Updated',
      );
      await shortcutProvider.updateShortcut(updated);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(shortcutProvider.allShortcuts.first.title, 'Save File Updated');

      // Step 4: Toggle favorite
      await shortcutProvider.toggleFavorite(newShortcut.id);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(shortcutProvider.allShortcuts.first.favorite, true);

      // Step 5: Delete the shortcut
      await shortcutProvider.deleteShortcut(newShortcut.id);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(shortcutProvider.allShortcuts.length, 0);
    });

    testWidgets('should handle search flow with multiple shortcuts', (WidgetTester tester) async {
      final shortcutProvider = ShortcutProvider();

      // Create multiple shortcuts
      final shortcuts = [
        ShortcutKey(title: 'Save', shortcut: 'Ctrl+S'),
        ShortcutKey(title: 'Open', shortcut: 'Ctrl+O'),
        ShortcutKey(title: 'New', shortcut: 'Ctrl+N'),
      ];

      for (final shortcut in shortcuts) {
        await shortcutProvider.addShortcut(shortcut);
      }

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Search for specific shortcut
      await shortcutProvider.searchShortcuts('Save');
      expect(shortcutProvider.shortcuts.length, 1);

      // Clear search
      await shortcutProvider.searchShortcuts('');
      expect(shortcutProvider.shortcuts.length, 3);

      // Search by shortcut key
      await shortcutProvider.searchShortcuts('Ctrl+O');
      expect(shortcutProvider.shortcuts.length, 1);
      expect(shortcutProvider.shortcuts.first.shortcut, 'Ctrl+O');
    });

    testWidgets('should handle favorites filter', (WidgetTester tester) async {
      final shortcutProvider = ShortcutProvider();

      // Create shortcuts with different favorite status
      final favorite1 = ShortcutKey(
        title: 'Favorite 1',
        shortcut: 'Ctrl+F1',
        favorite: true,
      );
      final favorite2 = ShortcutKey(
        title: 'Favorite 2',
        shortcut: 'Ctrl+F2',
        favorite: true,
      );
      final normal = ShortcutKey(
        title: 'Normal',
        shortcut: 'Ctrl+N',
        favorite: false,
      );

      await shortcutProvider.addShortcut(favorite1);
      await shortcutProvider.addShortcut(favorite2);
      await shortcutProvider.addShortcut(normal);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Load all shortcuts
      await shortcutProvider.loadShortcuts();
      expect(shortcutProvider.allShortcuts.length, 3);

      // Load only favorites
      await shortcutProvider.loadShortcuts(favoritesOnly: true);
      expect(shortcutProvider.allShortcuts.length, 2);
      expect(
        shortcutProvider.allShortcuts.every((s) => s.favorite),
        true,
      );
    });
  });
}

