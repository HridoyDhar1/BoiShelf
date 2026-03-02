/// Books repository for handling book-related operations
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../service/supabase_service.dart';

class BooksRepository {
  final SupabaseService _supabaseService;

  BooksRepository({SupabaseService? supabaseService})
    : _supabaseService = supabaseService ?? SupabaseService();

  SupabaseClient get _client => _supabaseService.client;

  /// Create a new book listing
  Future<String> createBook({
    required String sellerId,
    required String bookName,
    required double price,
    required String category,
    required String condition,
    required String description,
    List<String>? imageUrls,
    String? location,
    String? isbn,
    String? author,
    int? publicationYear,
    String? language,
    int? pages,
  }) async {
    try {
      final response = await _client
          .from(SupabaseConfig.booksTable)
          .insert({
            'seller_id': sellerId,
            'book_name': bookName,
            'price': price,
            'category': category,
            'condition': condition,
            'description': description,
            'image_urls': imageUrls ?? [],
            'location': location,
            'isbn': isbn,
            'author': author,
            'publication_year': publicationYear,
            'language': language,
            'pages': pages,
          })
          .select()
          .single();

      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to create book: $e');
    }
  }

  /// Get book by ID
  Future<Map<String, dynamic>?> getBook(String bookId) async {
    try {
      final response = await _client
          .from(SupabaseConfig.booksTable)
          .select()
          .eq('id', bookId)
          .single();

      return response;
    } catch (e) {
      return null;
    }
  }

  /// Get all books for a seller
  Future<List<Map<String, dynamic>>> getSellerBooks(String sellerId) async {
    try {
      final response = await _client
          .from(SupabaseConfig.booksTable)
          .select()
          .eq('seller_id', sellerId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch seller books: $e');
    }
  }

  /// Search books
  Future<List<Map<String, dynamic>>> searchBooks({
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
    String? location,
    String? condition,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      var request = _client
          .from(SupabaseConfig.booksTable)
          .select()
          .eq('is_sold', false);

      if (query != null && query.isNotEmpty) {
        request = request.ilike('book_name', '%$query%');
      }

      if (category != null && category.isNotEmpty) {
        request = request.eq('category', category);
      }

      if (minPrice != null) {
        request = request.gte('price', minPrice);
      }

      if (maxPrice != null) {
        request = request.lte('price', maxPrice);
      }

      if (location != null && location.isNotEmpty) {
        request = request.eq('location', location);
      }

      if (condition != null && condition.isNotEmpty) {
        request = request.eq('condition', condition);
      }

      final response = await request
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to search books: $e');
    }
  }

  /// Update book
  Future<void> updateBook({
    required String bookId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await _client
          .from(SupabaseConfig.booksTable)
          .update(updates)
          .eq('id', bookId);
    } catch (e) {
      throw Exception('Failed to update book: $e');
    }
  }

  /// Mark book as sold
  Future<void> markBookAsSold(String bookId) async {
    try {
      await updateBook(bookId: bookId, updates: {'is_sold': true});
    } catch (e) {
      throw Exception('Failed to mark book as sold: $e');
    }
  }

  /// Delete book (soft delete)
  Future<void> deleteBook(String bookId) async {
    try {
      await updateBook(
        bookId: bookId,
        updates: {'deleted_at': DateTime.now().toIso8601String()},
      );
    } catch (e) {
      throw Exception('Failed to delete book: $e');
    }
  }

  /// Increment book views
  Future<void> incrementBookViews(String bookId) async {
    try {
      final book = await getBook(bookId);
      if (book != null) {
        final currentViews = (book['total_views'] as int?) ?? 0;
        await updateBook(
          bookId: bookId,
          updates: {'total_views': currentViews + 1},
        );
      }
    } catch (e) {
      // Silently fail on view increment
    }
  }

  /// Get featured books
  Future<List<Map<String, dynamic>>> getFeaturedBooks({int limit = 10}) async {
    try {
      final response = await _client
          .from(SupabaseConfig.booksTable)
          .select()
          .eq('is_sold', false)
          .order('total_views', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch featured books: $e');
    }
  }
}
