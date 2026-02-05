// This is a basic test file to verify the app runs correctly
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notestack/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    
    // Verify that the app starts (this is a basic smoke test)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
