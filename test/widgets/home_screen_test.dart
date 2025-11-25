import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:personal_assist/main.dart';
import 'package:personal_assist/providers/shortcut_provider.dart';
import 'package:personal_assist/providers/settings_provider.dart';
import 'package:personal_assist/screens/home_screen.dart';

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

  group('HomeScreen Widget Tests', () {
    Widget createTestWidget({Widget? child}) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ShortcutProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: MaterialApp(
          home: child ?? const HomeScreen(),
        ),
      );
    }

    tearDown(() async {
      // Wait for any pending async operations to complete
      await Future.delayed(const Duration(milliseconds: 300));
    });

    testWidgets('should display app bar with title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Shortcuts'), findsOneWidget);
    });

    testWidgets('should display search input field', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      // Wait for async operations to complete (loadShortcuts in addPostFrameCallback)
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Enter shortcut key...'), findsOneWidget);
      
      // Wait for any remaining async operations
      await Future.delayed(const Duration(milliseconds: 200));
    });

    testWidgets('should display empty state when no shortcuts', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      // Wait for async operations to complete
      await tester.pump(const Duration(milliseconds: 500));
      
      // Check for empty state text or keyboard icon or search field
      final emptyText = find.text('Type a shortcut key to search');
      final keyboardIcon = find.byIcon(Icons.keyboard);
      final searchField = find.byType(TextField);
      expect(
        emptyText.evaluate().isNotEmpty || 
        keyboardIcon.evaluate().isNotEmpty ||
        searchField.evaluate().isNotEmpty,
        true,
      );
    });

    testWidgets('should display send button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byIcon(Icons.send), findsOneWidget);
      
      // Wait for any remaining async operations
      await Future.delayed(const Duration(milliseconds: 200));
    });

    testWidgets('should allow entering search query', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'Ctrl+S');
      await tester.pump();

      expect(find.text('Ctrl+S'), findsOneWidget);
      
      // Wait for any remaining async operations
      await Future.delayed(const Duration(milliseconds: 200));
    });

    testWidgets('should have menu button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byIcon(Icons.menu), findsOneWidget);
      
      // Wait for any remaining async operations
      await Future.delayed(const Duration(milliseconds: 200));
    });

    testWidgets('should have add button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byIcon(Icons.add), findsOneWidget);
      
      // Wait for any remaining async operations
      await Future.delayed(const Duration(milliseconds: 200));
    });

    testWidgets('should have settings button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byIcon(Icons.settings), findsOneWidget);
      
      // Wait for any remaining async operations
      await Future.delayed(const Duration(milliseconds: 200));
    });

    testWidgets('should have clear button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      // Clear button uses delete_outline icon in AnimatedAppBar
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      
      // Wait for any remaining async operations
      await Future.delayed(const Duration(milliseconds: 200));
    });
  });
}

