import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notestack/features/home/screens/about_screen.dart';

void main() {
  group('AboutScreen Tests', () {
    testWidgets('displays app name and version', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AboutScreen(),
        ),
      );

      expect(find.text('NoteStack'), findsOneWidget);
      expect(find.text('Version 1.0.0'), findsOneWidget);
    });

    testWidgets('displays developer information', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AboutScreen(),
        ),
      );

      expect(find.text('Cloud Computing Cell'), findsOneWidget);
      expect(find.text('AKGEC, Ghaziabad'), findsOneWidget);
      expect(find.text('Ajay Kumar Garg Engineering College'), findsOneWidget);
    });

    testWidgets('displays key features', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AboutScreen(),
        ),
      );

      expect(find.text('Key Features'), findsOneWidget);
      expect(find.text('Study Resources'), findsOneWidget);
      expect(find.text('Attendance Tracker'), findsOneWidget);
      expect(find.text('AKTU Circulars'), findsOneWidget);
    });

    testWidgets('has working back button in AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
                },
                child: const Text('Open About'),
              ),
            ),
          ),
        ),
      );

      // Tap the button to open AboutScreen
      await tester.tap(find.text('Open About'));
      await tester.pumpAndSettle();

      // Verify AboutScreen is displayed
      expect(find.text('About'), findsOneWidget);
      
      // Find and tap the back button
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Verify we're back to the original screen
      expect(find.text('Open About'), findsOneWidget);
    });

    testWidgets('is scrollable', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AboutScreen(),
        ),
      );

      // Verify the screen has a scrollable widget
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}
