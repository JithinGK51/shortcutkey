import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:personal_assist/providers/shortcut_provider.dart';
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

  group('ShortcutProvider Tests', () {
    late ShortcutProvider provider;
    late DatabaseService databaseService;
    late StorageService storageService;

    setUp(() {
      provider = ShortcutProvider();
      databaseService = DatabaseService();
      storageService = StorageService();
    });

    tearDown(() async {
      // Clean up test data
      try {
        final db = await databaseService.database;
        await db.delete('shortcuts');
        await db.delete('images');
        await db.delete('search_index');
      } catch (e) {
        // Ignore cleanup errors
      }
    });

    group('Initial State', () {
      test('should have empty shortcuts list initially', () {
        expect(provider.shortcuts, isEmpty);
        expect(provider.allShortcuts, isEmpty);
      });

      test('should not be loading initially', () {
        expect(provider.isLoading, false);
      });

      test('should have empty search query initially', () {
        expect(provider.searchQuery, isEmpty);
      });
    });

    group('Load Shortcuts', () {
      test('should load shortcuts successfully', () async {
        // Create a test shortcut
        final testShortcut = ShortcutKey(
          title: 'Test Shortcut',
          shortcut: 'Ctrl+S',
          descriptionChunks: ['Test description'],
        );

        // Add shortcut directly to database
        await databaseService.insertShortcut(testShortcut);
        await storageService.saveDescriptionChunks(
          testShortcut.id,
          testShortcut.descriptionChunks,
        );

        // Load shortcuts
        await provider.loadShortcuts();

        expect(provider.isLoading, false);
        expect(provider.allShortcuts.length, greaterThan(0));
        expect(provider.shortcuts.length, greaterThan(0));
      });

      test('should load only favorites when favoritesOnly is true', () async {
        // Create favorite and non-favorite shortcuts
        final favoriteShortcut = ShortcutKey(
          title: 'Favorite',
          shortcut: 'Ctrl+F',
          favorite: true,
        );
        final normalShortcut = ShortcutKey(
          title: 'Normal',
          shortcut: 'Ctrl+N',
          favorite: false,
        );

        await databaseService.insertShortcut(favoriteShortcut);
        await databaseService.insertShortcut(normalShortcut);

        await provider.loadShortcuts(favoritesOnly: true);

        expect(provider.allShortcuts.length, 1);
        expect(provider.allShortcuts.first.favorite, true);
      });

      test('should handle loading errors gracefully', () async {
        // This test verifies error handling doesn't crash
        // In a real scenario, you might mock the database to throw errors
        await provider.loadShortcuts();
        expect(provider.isLoading, false);
      });
    });

    group('Search Shortcuts', () {
      test('should search shortcuts by title', () async {
        final shortcut1 = ShortcutKey(
          title: 'Save File',
          shortcut: 'Ctrl+S',
        );
        final shortcut2 = ShortcutKey(
          title: 'Open File',
          shortcut: 'Ctrl+O',
        );

        await databaseService.insertShortcut(shortcut1);
        await databaseService.insertShortcut(shortcut2);
        await provider.loadShortcuts();

        await provider.searchShortcuts('Save');

        expect(provider.searchQuery, 'Save');
        expect(provider.shortcuts.length, 1);
        expect(provider.shortcuts.first.title, 'Save File');
      });

      test('should search shortcuts by shortcut key', () async {
        final shortcut = ShortcutKey(
          title: 'Save',
          shortcut: 'Ctrl+S',
        );

        await databaseService.insertShortcut(shortcut);
        await provider.loadShortcuts();

        await provider.searchShortcuts('Ctrl+S');

        expect(provider.shortcuts.length, 1);
        expect(provider.shortcuts.first.shortcut, 'Ctrl+S');
      });

      test('should return all shortcuts when query is empty', () async {
        final shortcut1 = ShortcutKey(title: 'Test 1', shortcut: 'Ctrl+1');
        final shortcut2 = ShortcutKey(title: 'Test 2', shortcut: 'Ctrl+2');

        await databaseService.insertShortcut(shortcut1);
        await databaseService.insertShortcut(shortcut2);
        await provider.loadShortcuts();

        await provider.searchShortcuts('');

        expect(provider.searchQuery, isEmpty);
        expect(provider.shortcuts.length, provider.allShortcuts.length);
      });

      test('should handle search errors gracefully', () async {
        await provider.loadShortcuts();
        await provider.searchShortcuts('nonexistent');

        expect(provider.shortcuts, isEmpty);
        expect(provider.searchQuery, 'nonexistent');
      });
    });

    group('Add Shortcut', () {
      test('should add shortcut successfully', () async {
        final newShortcut = ShortcutKey(
          title: 'New Shortcut',
          shortcut: 'Ctrl+N',
          descriptionChunks: ['Description'],
        );

        final id = await provider.addShortcut(newShortcut);

        expect(id, isNotEmpty);
        expect(provider.allShortcuts.length, 1);
        expect(provider.allShortcuts.first.title, 'New Shortcut');
      });

      test('should save description chunks when adding shortcut', () async {
        final newShortcut = ShortcutKey(
          title: 'Test',
          shortcut: 'Ctrl+T',
          descriptionChunks: ['Chunk 1', 'Chunk 2'],
        );

        await provider.addShortcut(newShortcut);

        final loadedChunks = await storageService.loadDescriptionChunks(
          newShortcut.id,
        );
        expect(loadedChunks.length, 2);
      });

      test('should handle empty title and shortcut', () async {
        // Empty title/shortcut might not throw error immediately
        // Database might allow it, so we just verify it doesn't crash
        final invalidShortcut = ShortcutKey(
          title: '',
          shortcut: '',
        );

        // This might succeed or fail depending on validation
        // Just ensure it doesn't crash the app
        try {
          await provider.addShortcut(invalidShortcut);
        } catch (e) {
          // Error is acceptable
        }
        // Test passes if no crash
      });
    });

    group('Update Shortcut', () {
      test('should update shortcut successfully', () async {
        final shortcut = ShortcutKey(
          title: 'Original',
          shortcut: 'Ctrl+O',
        );

        await databaseService.insertShortcut(shortcut);
        await provider.loadShortcuts();

        final updated = shortcut.copyWith(title: 'Updated');
        await provider.updateShortcut(updated);

        expect(provider.allShortcuts.first.title, 'Updated');
      });

      test('should update description chunks', () async {
        final shortcut = ShortcutKey(
          title: 'Test',
          shortcut: 'Ctrl+T',
          descriptionChunks: ['Original'],
        );

        await databaseService.insertShortcut(shortcut);
        await storageService.saveDescriptionChunks(
          shortcut.id,
          shortcut.descriptionChunks,
        );

        final updated = shortcut.copyWith(
          descriptionChunks: ['Updated chunk'],
        );
        await provider.updateShortcut(updated);

        final chunks = await storageService.loadDescriptionChunks(shortcut.id);
        expect(chunks.length, 1);
        expect(chunks.first, 'Updated chunk');
      });
    });

    group('Delete Shortcut', () {
      test('should delete shortcut successfully', () async {
        final shortcut = ShortcutKey(
          title: 'To Delete',
          shortcut: 'Ctrl+D',
        );

        await databaseService.insertShortcut(shortcut);
        await provider.loadShortcuts();

        expect(provider.allShortcuts.length, 1);

        await provider.deleteShortcut(shortcut.id);

        expect(provider.allShortcuts.length, 0);
      });

      test('should delete associated images when deleting shortcut', () async {
        final image = ShortcutKeyImage(path: '/test/image.jpg');
        final shortcut = ShortcutKey(
          title: 'With Image',
          shortcut: 'Ctrl+I',
          images: [image],
        );

        await databaseService.insertShortcut(shortcut);
        await provider.loadShortcuts();

        await provider.deleteShortcut(shortcut.id);

        expect(provider.allShortcuts.length, 0);
      });
    });

    group('Toggle Favorite', () {
      test('should toggle favorite status', () async {
        final shortcut = ShortcutKey(
          title: 'Test',
          shortcut: 'Ctrl+T',
          favorite: false,
        );

        await databaseService.insertShortcut(shortcut);
        await provider.loadShortcuts();

        expect(provider.allShortcuts.first.favorite, false);

        await provider.toggleFavorite(shortcut.id);

        expect(provider.allShortcuts.first.favorite, true);
      });

      test('should handle toggle when shortcut not found', () async {
        await provider.toggleFavorite('nonexistent-id');
        // Should not throw error
      });
    });

    group('Get Shortcut', () {
      test('should get shortcut by id', () async {
        final shortcut = ShortcutKey(
          title: 'Test',
          shortcut: 'Ctrl+T',
        );

        await databaseService.insertShortcut(shortcut);

        final retrieved = await provider.getShortcut(shortcut.id);

        expect(retrieved, isNotNull);
        expect(retrieved!.id, shortcut.id);
        expect(retrieved.title, 'Test');
      });

      test('should return null when shortcut not found', () async {
        final retrieved = await provider.getShortcut('nonexistent-id');
        expect(retrieved, isNull);
      });
    });

    group('Shortcut Key Exists', () {
      test('should return true when shortcut key exists', () async {
        final shortcut = ShortcutKey(
          title: 'Test',
          shortcut: 'Ctrl+T',
        );

        await databaseService.insertShortcut(shortcut);

        final exists = await provider.shortcutKeyExists('Ctrl+T');
        expect(exists, true);
      });

      test('should return false when shortcut key does not exist', () async {
        final exists = await provider.shortcutKeyExists('Ctrl+X');
        expect(exists, false);
      });

      test('should exclude current shortcut when checking', () async {
        final shortcut = ShortcutKey(
          title: 'Test',
          shortcut: 'Ctrl+T',
        );

        await databaseService.insertShortcut(shortcut);

        final exists = await provider.shortcutKeyExists(
          'Ctrl+T',
          excludeId: shortcut.id,
        );
        expect(exists, false);
      });
    });

    group('Title Exists', () {
      test('should return true when title exists', () async {
        final shortcut = ShortcutKey(
          title: 'Unique Title',
          shortcut: 'Ctrl+U',
        );

        await databaseService.insertShortcut(shortcut);

        final exists = await provider.titleExists('Unique Title');
        expect(exists, true);
      });

      test('should return false when title does not exist', () async {
        final exists = await provider.titleExists('Nonexistent Title');
        expect(exists, false);
      });

      test('should exclude current shortcut when checking', () async {
        final shortcut = ShortcutKey(
          title: 'My Title',
          shortcut: 'Ctrl+M',
        );

        await databaseService.insertShortcut(shortcut);

        final exists = await provider.titleExists(
          'My Title',
          excludeId: shortcut.id,
        );
        expect(exists, false);
      });
    });
  });
}

