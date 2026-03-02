import 'package:book/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App integration test', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Verify app starts successfully
    expect(find.byType(MaterialApp), findsWidgets);
  });
}
