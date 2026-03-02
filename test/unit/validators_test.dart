import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validator Unit Tests', () {
    test('Email validation should accept valid emails', () {
      final validEmails = [
        'user@example.com',
        'test.user@domain.co.uk',
        'name+tag@example.com',
      ];

      for (final email in validEmails) {
        expect(
          isValidEmail(email),
          isTrue,
          reason: 'Email $email should be valid',
        );
      }
    });

    test('Email validation should reject invalid emails', () {
      final invalidEmails = [
        'invalid.email',
        '@example.com',
        'user@',
        'user name@example.com',
      ];

      for (final email in invalidEmails) {
        expect(
          isValidEmail(email),
          isFalse,
          reason: 'Email $email should be invalid',
        );
      }
    });

    test('Password validation should enforce strong passwords', () {
      final validPasswords = [
        'SecurePass123!',
        'MyP@ssw0rd',
        'Complex_Pass@2024',
      ];

      for (final password in validPasswords) {
        expect(
          isStrongPassword(password),
          isTrue,
          reason: 'Password $password should be strong',
        );
      }
    });

    test('Password validation should reject weak passwords', () {
      final weakPasswords = ['123456', 'password', 'abc', ''];

      for (final password in weakPasswords) {
        expect(
          isStrongPassword(password),
          isFalse,
          reason: 'Password $password should be weak',
        );
      }
    });

    test('Book title validation should accept valid titles', () {
      final validTitles = ['The Great Gatsby', 'To Kill a Mockingbird', '1984'];

      for (final title in validTitles) {
        expect(
          isValidTitle(title),
          isTrue,
          reason: 'Title $title should be valid',
        );
      }
    });

    test('Book title validation should reject invalid titles', () {
      final invalidTitles = ['', '   ', 'a'];

      for (final title in invalidTitles) {
        expect(
          isValidTitle(title),
          isFalse,
          reason: 'Title "$title" should be invalid',
        );
      }
    });

    test('Price validation should accept valid prices', () {
      final validPrices = ['100', '500.50', '0.99', '9999.99'];

      for (final price in validPrices) {
        expect(
          isValidPrice(price),
          isTrue,
          reason: 'Price $price should be valid',
        );
      }
    });

    test('Price validation should reject invalid prices', () {
      final invalidPrices = ['-100', 'abc', '', '100000000'];

      for (final price in invalidPrices) {
        expect(
          isValidPrice(price),
          isFalse,
          reason: 'Price $price should be invalid',
        );
      }
    });
  });
}

// Simple validator functions for testing
bool isValidEmail(String email) {
  final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
  return regex.hasMatch(email);
}

bool isStrongPassword(String password) {
  return password.length >= 8 &&
      RegExp(r'[A-Z]').hasMatch(password) &&
      RegExp(r'[0-9]').hasMatch(password) &&
      RegExp(r'[!@#$%^&*]').hasMatch(password);
}

bool isValidTitle(String title) {
  return title.trim().isNotEmpty && title.trim().length > 2;
}

bool isValidPrice(String price) {
  try {
    final regex = RegExp(r'^[0-9]+(\.[0-9]{1,2})?$');
    if (!regex.hasMatch(price)) return false;
    final priceValue = double.parse(price);
    return priceValue > 0 && priceValue <= 99999;
  } catch (e) {
    return false;
  }
}
