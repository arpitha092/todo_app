import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('App loads without errors and shows MaterialApp',
      (WidgetTester tester) async {
    // Render the app
    await tester.pumpWidget(const MyApp());

    // Check that MaterialApp is present
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
