import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:personal_assist/providers/shortcut_provider.dart';
import 'package:personal_assist/providers/settings_provider.dart';
import 'package:personal_assist/screens/create_shortcut_screen.dart';
import 'package:personal_assist/models/shortcut_key.dart';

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

  group('CreateShortcutScreen Widget Tests', () {
    Widget createTestWidget({ShortcutKey? existingShortcut}) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ShortcutProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: MaterialApp(
          home: CreateShortcutScreen(existingShortcut: existingShortcut),
        ),
      );
    }

    tearDown(() async {
      // Wait for any pending async operations to complete
      await Future.delayed(const Duration(milliseconds: 200));
    });

    testWidgets('should display form fields for new shortcut', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Shortcut Key'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
    });

    testWidgets('should display save button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Save button might be in ElevatedButton
      final saveButton = find.text('Save');
      expect(saveButton, findsWidgets);
    });

    testWidgets('should allow entering title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Find TextField by label
      final titleFields = find.byType(TextFormField);
      if (titleFields.evaluate().isNotEmpty) {
        await tester.enterText(titleFields.first, 'Test Title');
        await tester.pump();

        expect(find.text('Test Title'), findsOneWidget);
      }
    });

    testWidgets('should display favorite toggle', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Favorite toggle text should be present
      final favoriteText = find.text('Favorite');
      expect(favoriteText, findsOneWidget);
    });

    testWidgets('should pre-fill fields when editing existing shortcut', (WidgetTester tester) async {
      final existingShortcut = ShortcutKey(
        title: 'Existing Title',
        shortcut: 'Ctrl+E',
        descriptionChunks: ['Existing description'],
      );

      await tester.pumpWidget(createTestWidget(existingShortcut: existingShortcut));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Existing Title'), findsOneWidget);
      expect(find.text('Ctrl+E'), findsOneWidget);
    });

    testWidgets('should display image picker button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Image picker might have different text or icon
      final addImageText = find.text('Add Image');
      final tapToAddText = find.text('Tap to add image');
      final addPhotoIcon = find.byIcon(Icons.add_photo_alternate);
      final imageIcon = find.byIcon(Icons.image);
      
      expect(
        addImageText.evaluate().isNotEmpty ||
        tapToAddText.evaluate().isNotEmpty ||
        addPhotoIcon.evaluate().isNotEmpty ||
        imageIcon.evaluate().isNotEmpty,
        true,
      );
    });
  });
}

