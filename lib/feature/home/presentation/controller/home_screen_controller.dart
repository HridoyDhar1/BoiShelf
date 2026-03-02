import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import '../../data/model/seller_model.dart';
import 'dart:async';

/// Scalable controller for home screen
class HomeScreenController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Observable state
  final books = <dynamic>[].obs;
  final topSellers = <SellerModel>[].obs;
  final bookmarkedBooks = <String>{}.obs;
  final searchResults = <dynamic>[].obs;

  // Loading states
  final isLoadingBooks = false.obs;
  final isLoadingBookmarks = false.obs;
  final isLoadingTopSellers = false.obs;
  final isSearching = false.obs;

  // Pagination
  int _lastBookId = 0;
  bool _hasMoreBooks = true;
  static const int pageSize = 20;

  // Caching
  Timer? _searchDebounce;
  String? _lastSearchQuery;

  late String currentUid;

  @override
  void onInit() {
    super.onInit();
    final user = _supabase.auth.currentUser;
    if (user != null) {
      currentUid = user.id;
      _initializeData();
    }
  }

  Future<void> _initializeData() async {
    await Future.wait([loadInitialBooks(), loadBookmarks(), loadTopSellers()]);
  }

  /// Load initial page of books
  Future<void> loadInitialBooks() async {
    try {
      isLoadingBooks.value = true;
      _lastBookId = 0;
      books.clear();

      await loadMoreBooks();
    } catch (e) {
      print('Error loading initial books: $e');
    } finally {
      isLoadingBooks.value = false;
    }
  }

  /// Load next page of books with pagination
  Future<void> loadMoreBooks() async {
    if (isLoadingBooks.value || !_hasMoreBooks) return;

    try {
      isLoadingBooks.value = true;

      // Query books with pagination
      final response = await _supabase
          .from('books')
          .select()
          .order('created_at', ascending: false)
          .range(_lastBookId, _lastBookId + pageSize);

      final newBooks = (response as List).cast<Map<String, dynamic>>();

      // Check if there are more documents
      _hasMoreBooks = newBooks.length >= pageSize;

      if (newBooks.isNotEmpty) {
        _lastBookId += pageSize;
        books.addAll(newBooks);
      }
    } catch (e) {
      print('Error loading more books: $e');
    } finally {
      isLoadingBooks.value = false;
    }
  }

  /// Load user's bookmarked books
  Future<void> loadBookmarks() async {
    try {
      isLoadingBookmarks.value = true;

      final response = await _supabase
          .from('saved_books')
          .select()
          .eq('user_id', currentUid);

      final bookmarksList = (response as List).cast<Map<String, dynamic>>();
      bookmarkedBooks.addAll(
        bookmarksList.map((doc) => doc['book_id'] as String),
      );
    } catch (e) {
      print('Error loading bookmarks: $e');
    } finally {
      isLoadingBookmarks.value = false;
    }
  }

  /// Toggle bookmark for a book
  Future<void> toggleBookmark(String bookId, String bookName) async {
    try {
      if (bookmarkedBooks.contains(bookId)) {
        // Remove bookmark
        await _supabase
            .from('saved_books')
            .delete()
            .eq('user_id', currentUid)
            .eq('book_id', bookId);
        bookmarkedBooks.removeWhere((id) => id == bookId);
        Get.snackbar('Removed', 'Removed from saved items');
      } else {
        // Add bookmark
        await _supabase.from('saved_books').insert({
          'user_id': currentUid,
          'book_id': bookId,
          'book_name': bookName,
          'saved_at': DateTime.now().toIso8601String(),
        });
        bookmarkedBooks.add(bookId);
        Get.snackbar('Saved', 'Added to saved items');
      }
    } catch (e) {
      print('Error toggling bookmark: $e');
      Get.snackbar('Error', 'Failed to update bookmark');
    }
  }

  /// Load top sellers efficiently
  Future<void> loadTopSellers() async {
    try {
      isLoadingTopSellers.value = true;

      // Get top books by seller using aggregation
      final booksResponse = await _supabase.from('books').select().limit(1000);

      final booksList = (booksResponse as List).cast<Map<String, dynamic>>();

      // Count books per seller
      Map<String, int> sellerBooksCount = {};
      for (var book in booksList) {
        final sellerId = book['user_id'] as String?;
        if (sellerId != null) {
          sellerBooksCount[sellerId] = (sellerBooksCount[sellerId] ?? 0) + 1;
        }
      }

      // Get top sellers
      List<SellerModel> sellers = [];
      final topSellerIds = sellerBooksCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Fetch only top 6 sellers details in parallel
      final futures = topSellerIds.take(6).map((entry) async {
        try {
          final userResponse = await _supabase
              .from('users')
              .select()
              .eq('id', entry.key)
              .maybeSingle();

          if (userResponse != null) {
            final userData = userResponse;
            return SellerModel(
              name: userData['name'] ?? userData['full_name'] ?? 'Unknown',
              earning: entry.value.toDouble(),
              avatarPath: userData['profile_image'] ?? '',
              booksCount: entry.value,
              uid: entry.key,
            );
          }
        } catch (e) {
          print('Error fetching seller ${entry.key}: $e');
        }
        return null;
      });

      final results = await Future.wait(futures);
      sellers = results.whereType<SellerModel>().toList();

      topSellers.value = sellers;
    } catch (e) {
      print('Error loading top sellers: $e');
    } finally {
      isLoadingTopSellers.value = false;
    }
  }

  /// Search books with debouncing
  void searchBooks(String query) {
    _searchDebounce?.cancel();

    if (query.isEmpty) {
      searchResults.clear();
      _lastSearchQuery = null;
      isSearching.value = false;
      return;
    }

    isSearching.value = true;
    _lastSearchQuery = query;

    // Debounce search
    _searchDebounce = Timer(const Duration(milliseconds: 300), () async {
      await _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    try {
      final searchLower = query.toLowerCase();

      // Efficient search from cached books
      final results = books.where((doc) {
        final data = doc /* already a Map */;
        final title = (data['book_name'] ?? '').toString().toLowerCase();
        final author = (data['author'] ?? '').toString().toLowerCase();
        final category = (data['category'] ?? '').toString().toLowerCase();

        return title.contains(searchLower) ||
            author.contains(searchLower) ||
            category.contains(searchLower);
      }).toList();

      searchResults.value = results.take(20).toList();
    } catch (e) {
      print('Error performing search: $e');
    } finally {
      isSearching.value = false;
    }
  }

  /// Reset search
  void clearSearch() {
    _searchDebounce?.cancel();
    searchResults.clear();
    _lastSearchQuery = null;
    isSearching.value = false;
  }

  /// Refresh all data
  Future<void> refreshData() async {
    await Future.wait([loadInitialBooks(), loadTopSellers()]);
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }
}
