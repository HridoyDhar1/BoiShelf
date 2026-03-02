import 'package:book/features/home/data/models/book_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class HomeRemoteDataSource {
  Future<List<BookModel>> getBooks({int limit = 300});
  Future<List<SellerModel>> getTopSellers();
  Future<void> toggleBookmark(String userId, String bookId, String bookName);
  Future<Set<String>> getBookmarks(String userId);
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final SupabaseClient supabaseClient;

  HomeRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<List<BookModel>> getBooks({int limit = 300}) async {
    try {
      final response = await supabaseClient
          .from('books')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((book) => BookModel.fromJson(book as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch books: $e');
    }
  }

  @override
  Future<List<SellerModel>> getTopSellers() async {
    try {
      final booksResponse = await supabaseClient
          .from('books')
          .select('seller_id');

      Map<String, int> sellerBooksCount = {};
      for (var book in (booksResponse as List)) {
        final uid = book['seller_id'] as String?;
        if (uid != null) {
          sellerBooksCount[uid] = (sellerBooksCount[uid] ?? 0) + 1;
        }
      }

      List<SellerModel> sellers = [];
      for (var entry in sellerBooksCount.entries) {
        try {
          final userResponse = await supabaseClient
              .from('user_profiles')
              .select()
              .eq('user_id', entry.key)
              .maybeSingle();

          if (userResponse != null) {
            sellers.add(
              SellerModel(
                uid: entry.key,
                name: userResponse['name'] ?? 'Unknown',
                avatarPath: userResponse['image_url'] ?? '',
                earning: entry.value.toDouble(),
                booksCount: entry.value,
              ),
            );
          }
        } catch (_) {}
      }

      sellers.sort((a, b) => b.booksCount.compareTo(a.booksCount));
      return sellers.take(6).toList();
    } catch (e) {
      throw Exception('Failed to fetch sellers: $e');
    }
  }

  @override
  Future<void> toggleBookmark(
    String userId,
    String bookId,
    String bookName,
  ) async {
    try {
      final existing = await supabaseClient
          .from('saved_books')
          .select()
          .eq('user_id', userId)
          .eq('book_id', bookId)
          .maybeSingle();

      if (existing != null) {
        await supabaseClient
            .from('saved_books')
            .delete()
            .eq('user_id', userId)
            .eq('book_id', bookId);
      } else {
        await supabaseClient.from('saved_books').insert({
          'user_id': userId,
          'book_id': bookId,
          'book_name': bookName,
          'saved_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Failed to toggle bookmark: $e');
    }
  }

  @override
  Future<Set<String>> getBookmarks(String userId) async {
    try {
      final response = await supabaseClient
          .from('saved_books')
          .select('book_id')
          .eq('user_id', userId);

      return (response as List)
          .map((item) => item['book_id'] as String)
          .toSet();
    } catch (e) {
      return <String>{};
    }
  }
}
