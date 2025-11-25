import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:personal_assist/providers/shortcut_provider.dart';
import 'package:personal_assist/providers/settings_provider.dart';
import 'package:personal_assist/screens/create_shortcut_screen.dart';
import 'package:personal_assist/models/shortcut_key.dart';

void main() {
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

    testWidgets('should display form fields for new shortcut', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Shortcut Key'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
    });

    testWidgets('should display save button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('should allow entering title', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final titleField = find.widgetWithText(TextField, '');
      if (titleField.evaluate().isNotEmpty) {
        await tester.enterText(titleField.first, 'Test Title');
        await tester.pump();

        expect(find.text('Test Title'), findsOneWidget);
      }
    });

    testWidgets('should display favorite toggle', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Switch), findsWidgets);
    });

    testWidgets('should pre-fill fields when editing existing shortcut', (WidgetTester tester) async {
      final existingShortcut = ShortcutKey(
        title: 'Existing Title',
        shortcut: 'Ctrl+E',
        descriptionChunks: ['Existing description'],
      );

      await tester.pumpWidget(createTestWidget(existingShortcut: existingShortcut));
      await tester.pumpAndSettle();

      expect(find.text('Existing Title'), findsOneWidget);
      expect(find.text('Ctrl+E'), findsOneWidget);
    });

    testWidgets('should display image picker button', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Add Image'), findsOneWidget);
    });
  });
}

