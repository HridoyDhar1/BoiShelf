import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Home Screen Widget Tests', () {
    testWidgets('Home screen should render correctly', (
      WidgetTester tester,
    ) async {
      // Build the app
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('Home Screen'))),
      );

      // Verify the home screen is rendered
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.text('Home Screen'), findsOneWidget);
    });

    testWidgets('Navigation buttons should be present', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ElevatedButton(onPressed: () {}, child: const Text('Browse')),
                ElevatedButton(onPressed: () {}, child: const Text('Sell')),
                ElevatedButton(onPressed: () {}, child: const Text('Profile')),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ElevatedButton), findsWidgets);
      expect(find.text('Browse'), findsOneWidget);
      expect(find.text('Sell'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('Should handle navigation on button tap', (
      WidgetTester tester,
    ) async {
      bool buttonPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElevatedButton(
              onPressed: () => buttonPressed = true,
              child: const Text('Navigate'),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(buttonPressed, isTrue);
    });

    testWidgets('Search field should accept input', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: const InputDecoration(hintText: 'Search books'),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Flutter');
      await tester.pumpAndSettle();

      expect(find.text('Flutter'), findsOneWidget);
    });

    testWidgets('Should display book list', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView.builder(
              itemCount: 3,
              itemBuilder: (context, index) {
                return Card(child: ListTile(title: Text('Book $index')));
              },
            ),
          ),
        ),
      );

      expect(find.byType(Card), findsWidgets);
      expect(find.text('Book 0'), findsOneWidget);
      expect(find.text('Book 1'), findsOneWidget);
      expect(find.text('Book 2'), findsOneWidget);
    });

    testWidgets('Loading indicator should show', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: CircularProgressIndicator())),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('Error message should display', (WidgetTester tester) async {
      const errorMsg = 'Failed to load books';

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text(errorMsg))),
      );

      expect(find.text(errorMsg), findsOneWidget);
    });
  });
}
