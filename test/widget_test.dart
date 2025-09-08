import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('App loads without errors', (WidgetTester tester) async {
    // Render the app
    await tester.pumpWidget(const MyApp());

    // Check that MaterialApp is present (basic sanity check)
    expect(find.byType(MaterialApp), findsOneWidget);

    // Optional: Check for title text (if you want)
    expect(find.text('To-Do with Supabase'), findsOneWidget);
  });
}
