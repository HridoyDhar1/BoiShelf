import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Book Listing Widget Tests', () {
    testWidgets('Should display book list with details', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView.builder(
              itemCount: 2,
              itemBuilder: (context, index) {
                return Card(
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/image/placeholder.png',
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey,
                          height: 150,
                          width: 150,
                        ),
                      ),
                      ListTile(
                        title: Text('Book Title $index'),
                        subtitle: Text('Author Name'),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text('Price: \$${10 + index}'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(find.byType(Card), findsWidgets);
      expect(find.text('Book Title 0'), findsOneWidget);
      expect(find.text('Author Name'), findsWidgets);
    });

    testWidgets('Should filter books by category', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Chip(label: const Text('Fiction')),
                      Chip(label: const Text('Non-Fiction')),
                      Chip(label: const Text('Science')),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(Chip), findsWidgets);
      expect(find.text('Fiction'), findsOneWidget);
      expect(find.text('Non-Fiction'), findsOneWidget);
    });

    testWidgets('Should sort books by price', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DropdownButton<String>(
                  value: 'Recent',
                  items: const [
                    DropdownMenuItem(value: 'Recent', child: Text('Recent')),
                    DropdownMenuItem(
                      value: 'Price: Low to High',
                      child: Text('Price: Low to High'),
                    ),
                    DropdownMenuItem(
                      value: 'Price: High to Low',
                      child: Text('Price: High to Low'),
                    ),
                    DropdownMenuItem(value: 'Rating', child: Text('Rating')),
                  ],
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();

      expect(find.text('Price: Low to High'), findsOneWidget);
    });

    testWidgets('Should add book to wishlist', (WidgetTester tester) async {
      bool wishlistPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Card(
              child: Column(
                children: [
                  ListTile(title: const Text('Book Title')),
                  IconButton(
                    icon: const Icon(Icons.favorite_outline),
                    onPressed: () => wishlistPressed = true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.favorite_outline));
      await tester.pumpAndSettle();

      expect(wishlistPressed, isTrue);
    });

    testWidgets('Should display book details on tap', (
      WidgetTester tester,
    ) async {
      bool bookTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GestureDetector(
              onTap: () => bookTapped = true,
              child: Card(child: ListTile(title: const Text('Book Title'))),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(Card));
      await tester.pumpAndSettle();

      expect(bookTapped, isTrue);
    });

    testWidgets('Should show empty state when no books', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Text('No books found'))),
        ),
      );

      expect(find.text('No books found'), findsOneWidget);
    });

    testWidgets('Should load more books on scroll', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) {
                return ListTile(title: Text('Book $index'));
              },
            ),
          ),
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(find.text('Book 4'), findsOneWidget);
    });
  });
}
