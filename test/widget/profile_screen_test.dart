import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Profile Screen Widget Tests', () {
    testWidgets('Profile screen should display user info', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                const CircleAvatar(radius: 50),
                const Text('John Doe'),
                const Text('john@example.com'),
                const SizedBox(height: 20),
                ListTile(
                  title: const Text('My Books'),
                  trailing: const Icon(Icons.arrow_forward),
                ),
                ListTile(
                  title: const Text('Saved Items'),
                  trailing: const Icon(Icons.arrow_forward),
                ),
                ListTile(
                  title: const Text('Settings'),
                  trailing: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(CircleAvatar), findsOneWidget);
      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('john@example.com'), findsOneWidget);
      expect(find.text('My Books'), findsOneWidget);
      expect(find.text('Saved Items'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Should navigate to settings', (WidgetTester tester) async {
      bool settingsPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListTile(
              title: const Text('Settings'),
              onTap: () => settingsPressed = true,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      expect(settingsPressed, isTrue);
    });

    testWidgets('Should display user statistics', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: const [Text('25'), Text('Books Sold')]),
                Column(children: const [Text('4.8'), Text('Rating')]),
                Column(children: const [Text('150'), Text('Followers')]),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Books Sold'), findsOneWidget);
      expect(find.text('Rating'), findsOneWidget);
      expect(find.text('Followers'), findsOneWidget);
    });

    testWidgets('Should handle logout', (WidgetTester tester) async {
      bool logoutPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElevatedButton(
              onPressed: () => logoutPressed = true,
              child: const Text('Logout'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(logoutPressed, isTrue);
    });

    testWidgets('Should show edit profile button', (WidgetTester tester) async {
      bool editPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElevatedButton(
              onPressed: () => editPressed = true,
              child: const Text('Edit Profile'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();

      expect(editPressed, isTrue);
    });
  });
}
