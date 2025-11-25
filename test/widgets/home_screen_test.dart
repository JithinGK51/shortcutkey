import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:personal_assist/main.dart';
import 'package:personal_assist/providers/shortcut_provider.dart';
import 'package:personal_assist/providers/settings_provider.dart';
import 'package:personal_assist/screens/home_screen.dart';

void main() {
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

    testWidgets('should display app bar with title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Shortcuts'), findsOneWidget);
    });

    testWidgets('should display search input field', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Enter shortcut key...'), findsOneWidget);
    });

    testWidgets('should display empty state when no shortcuts', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Type a shortcut key to search'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard), findsOneWidget);
    });

    testWidgets('should display send button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.send), findsOneWidget);
    });

    testWidgets('should allow entering search query', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      final textField = find.byType(TextField);
      await tester.enterText(textField, 'Ctrl+S');
      await tester.pump();

      expect(find.text('Ctrl+S'), findsOneWidget);
    });

    testWidgets('should have menu button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.menu), findsOneWidget);
    });

    testWidgets('should have add button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should have settings button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.settings), findsOneWidget);
    });

    testWidgets('should have clear button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.clear_all), findsOneWidget);
    });
  });
}

