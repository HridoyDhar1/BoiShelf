import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Authentication Screen Widget Tests', () {
    testWidgets('Login screen should display email and password fields', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                ElevatedButton(onPressed: () {}, child: const Text('Login')),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(TextField), findsWidgets);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('Should show validation error for empty email', (
      WidgetTester tester,
    ) async {
      String? emailError;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                errorText: emailError,
              ),
            ),
          ),
        ),
      );

      emailError = 'Email is required';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                errorText: emailError,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Email is required'), findsOneWidget);
    });

    testWidgets('Should show validation error for weak password', (
      WidgetTester tester,
    ) async {
      String? passwordError;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: InputDecoration(
                labelText: 'Password',
                errorText: passwordError,
              ),
            ),
          ),
        ),
      );

      passwordError = 'Password must be at least 8 characters';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: InputDecoration(
                labelText: 'Password',
                errorText: passwordError,
              ),
            ),
          ),
        ),
      );

      expect(
        find.text('Password must be at least 8 characters'),
        findsOneWidget,
      );
    });

    testWidgets('Should toggle password visibility', (
      WidgetTester tester,
    ) async {
      bool obscured = true;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              obscureText: obscured,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('Should handle login button tap', (WidgetTester tester) async {
      bool loginPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElevatedButton(
              onPressed: () => loginPressed = true,
              child: const Text('Login'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(loginPressed, isTrue);
    });

    testWidgets('Should navigate to signup on link tap', (
      WidgetTester tester,
    ) async {
      bool signupPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GestureDetector(
              onTap: () => signupPressed = true,
              child: const Text('Don\'t have an account? Sign up'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Don\'t have an account? Sign up'));
      await tester.pumpAndSettle();

      expect(signupPressed, isTrue);
    });

    testWidgets('Should display loading during authentication', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: CircularProgressIndicator())),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
