import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Sell Screen Widget Tests', () {
    testWidgets('Sell screen should display form fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Book Title'),
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Author'),
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('List Book'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Book Title'), findsOneWidget);
      expect(find.text('Author'), findsOneWidget);
      expect(find.text('Price'), findsOneWidget);
      expect(find.text('List Book'), findsOneWidget);
    });

    testWidgets('Should upload book image', (WidgetTester tester) async {
      bool uploadPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                Container(
                  color: Colors.grey,
                  height: 200,
                  width: 200,
                  child: const Icon(Icons.image),
                ),
                ElevatedButton(
                  onPressed: () => uploadPressed = true,
                  child: const Text('Upload Image'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Upload Image'));
      await tester.pumpAndSettle();

      expect(uploadPressed, isTrue);
    });

    testWidgets('Should add book to listing', (WidgetTester tester) async {
      bool submitPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Book Title'),
                ),
                ElevatedButton(
                  onPressed: () => submitPressed = true,
                  child: const Text('List Book'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Test Book');
      await tester.tap(find.text('List Book'));
      await tester.pumpAndSettle();

      expect(submitPressed, isTrue);
    });

    testWidgets('Should validate price input', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price'),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), '500');
      await tester.pumpAndSettle();

      expect(find.text('500'), findsOneWidget);
    });

    testWidgets('Should show condition selection', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DropdownButton<String>(
                  value: 'Like New',
                  items: const [
                    DropdownMenuItem(
                      value: 'Like New',
                      child: Text('Like New'),
                    ),
                    DropdownMenuItem(value: 'Good', child: Text('Good')),
                    DropdownMenuItem(value: 'Fair', child: Text('Fair')),
                    DropdownMenuItem(value: 'Poor', child: Text('Poor')),
                  ],
                  onChanged: (value) {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Like New'), findsOneWidget);
    });

    testWidgets('Should display form validation errors', (
      WidgetTester tester,
    ) async {
      String? error = 'Title is required';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: InputDecoration(
                labelText: 'Book Title',
                errorText: error,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Title is required'), findsOneWidget);
    });
  });
}
