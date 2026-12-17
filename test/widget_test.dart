import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pamg_lab/main.dart';

void main() {
  testWidgets('Login page test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Logowanie'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Log in'), findsOneWidget);
  });
}