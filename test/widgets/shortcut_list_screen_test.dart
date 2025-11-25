import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:personal_assist/providers/shortcut_provider.dart';
import 'package:personal_assist/providers/settings_provider.dart';
import 'package:personal_assist/screens/shortcut_list_screen.dart';

void main() {
  group('ShortcutListScreen Widget Tests', () {
    Widget createTestWidget({bool favoritesOnly = false}) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ShortcutProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: MaterialApp(
          home: ShortcutListScreen(favoritesOnly: favoritesOnly),
        ),
      );
    }

    testWidgets('should display app bar with correct title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('All Shortcuts'), findsOneWidget);
    });

    testWidgets('should display favorites title when favoritesOnly is true', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(favoritesOnly: true));
      await tester.pumpAndSettle();

      expect(find.text('Favorites'), findsOneWidget);
    });

    testWidgets('should display sort tabs', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('A-Z'), findsOneWidget);
      expect(find.text('Special'), findsOneWidget);
      expect(find.text('Numbers'), findsOneWidget);
    });

    testWidgets('should display grid/list toggle button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.list), findsOneWidget);
    });

    testWidgets('should toggle between grid and list view', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final toggleButton = find.byIcon(Icons.list);
      await tester.tap(toggleButton);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.grid_view), findsOneWidget);
    });

    testWidgets('should display empty state when no shortcuts', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('No shortcuts found'), findsOneWidget);
    });
  });
}

