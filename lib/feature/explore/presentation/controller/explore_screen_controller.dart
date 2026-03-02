import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import 'package:book/core/service/pagination_service.dart';
import 'package:book/core/service/cache_service.dart';
import '../../data/model/book_model.dart';

/// Optimized Explore Screen Controller
/// Uses pagination and efficient search instead of loading all books
class ExploreScreenController extends GetxController {
  final RxList<Book> books = <Book>[].obs;
  final RxList<Book> searchResults = <Book>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxString searchQuery = ''.obs;
  final RxString lastSearchQuery = ''.obs;

  late PaginationService<Book> _paginationService;
  late CacheService _cacheService;

  static const String _booksCacheKey = 'explore_books_';
  static const Duration _cacheExpiry = Duration(minutes: 10);

  @override
  void onInit() {
    super.onInit();
    _cacheService = CacheService();
    _initializePaginationService();
    loadMoreBooks();
  }

  /// Initialize pagination service for books collection
  void _initializePaginationService() {
    _paginationService = PaginationService<Book>(
      tablePath: 'books',
      converter: (snapshot) => Book.fromMap(snapshot, snapshot['id'] as String),
      pageSize: 20,
    );
  }

  /// Load next page of books
  Future<void> loadMoreBooks() async {
    try {
      if (isLoading.value) return;

      isLoading.value = true;
      await _paginationService.loadNextPage();
      books.value = _paginationService.items;
    } catch (e) {
      print('Error loading books: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Reset pagination and load first page
  Future<void> resetBooks() async {
    try {
      isLoading.value = true;
      _paginationService.reset();
      await _paginationService.loadNextPage();
      books.value = _paginationService.items;
      searchResults.clear();
      lastSearchQuery.value = '';
    } catch (e) {
      print('Error resetting books: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Search books by name (server-side filtering)
  /// BEFORE: Loaded 300+ books into RAM, then filtered client-side
  /// AFTER: Server-side prefix search + limit to 20 results
  Future<void> searchBooksByName(String queryText) async {
    try {
      if (queryText.isEmpty) {
        searchResults.clear();
        lastSearchQuery.value = '';
        return;
      }

      // Check cache first (query-specific cache)
      final cacheKey = '$_booksCacheKey${queryText.toLowerCase()}';
      final cached = _cacheService.get<List<Book>>(cacheKey);
      if (cached != null) {
        searchResults.value = cached;
        lastSearchQuery.value = queryText;
        return;
      }

      isSearching.value = true;
      searchQuery.value = queryText;

      final lowerQuery = queryText.toLowerCase();

      // Use server-side prefix search with Supabase
      final results = await Supabase.instance.client
          .from('books')
          .select()
          .ilike('book_name', '%$queryText%')
          .limit(20);

      List<Book> searchBooks = (results as List)
          .map((doc) => Book.fromMap(doc as Map<String, dynamic>, doc['id']))
          .toList();

      // If few results, also search by description/author
      if (searchBooks.length < 10) {
        final additionalResults = await Supabase.instance.client
            .from('books')
            .select()
            .order('created_at', ascending: false)
            .limit(50);

        // Client-side filter for additional matches
        final additionalBooks = (additionalResults as List)
            .map((doc) => Book.fromMap(doc as Map<String, dynamic>, doc['id']))
            .where(
              (book) =>
                  book.bookName.toLowerCase().contains(lowerQuery) ||
                  (book.description.toLowerCase().contains(lowerQuery)),
            )
            .take(20)
            .toList();

        // Combine and deduplicate
        searchBooks = [
          ...searchBooks,
          ...additionalBooks,
        ].toSet().toList().take(20).toList();
      }

      // Sort by relevance
      searchBooks.sort((a, b) {
        final aTitle = a.bookName.toLowerCase();
        final bTitle = b.bookName.toLowerCase();

        // Exact match first
        if (aTitle == lowerQuery && bTitle != lowerQuery) return -1;
        if (aTitle != lowerQuery && bTitle == lowerQuery) return 1;

        // Starts with
        if (aTitle.startsWith(lowerQuery) && !bTitle.startsWith(lowerQuery))
          return -1;
        if (!aTitle.startsWith(lowerQuery) && bTitle.startsWith(lowerQuery))
          return 1;

        return 0;
      });

      // Cache results for 10 minutes
      _cacheService.put(cacheKey, searchBooks, ttl: _cacheExpiry);

      searchResults.value = searchBooks;
      lastSearchQuery.value = queryText;
    } catch (e) {
      print('Error searching books: $e');
      searchResults.clear();
    } finally {
      isSearching.value = false;
    }
  }

  /// Filter books by price range
  List<Book> filterByPrice(List<Book> bookList, {bool ascending = true}) {
    final sorted = List<Book>.from(bookList);
    sorted.sort((a, b) {
      final priceA = a.price;
      final priceB = b.price;
      return ascending ? priceA.compareTo(priceB) : priceB.compareTo(priceA);
    });
    return sorted;
  }

  /// Detect if user is asking for cheap books
  bool isCheapFilter(String message) {
    final lower = message.toLowerCase();
    return lower.contains('cheap') ||
        lower.contains('low price') ||
        lower.contains('lowest') ||
        lower.contains('least expensive') ||
        lower.contains('cheapest') ||
        lower.contains('budget') ||
        lower.contains('minimum price') ||
        lower.contains('afford');
  }

  /// Detect if user is asking for expensive books
  bool isExpensiveFilter(String message) {
    final lower = message.toLowerCase();
    return lower.contains('expensive') ||
        lower.contains('high price') ||
        lower.contains('highest') ||
        lower.contains('premium') ||
        lower.contains('luxury') ||
        lower.contains('maximum price');
  }

  /// Check if has more books to load
  bool get hasMoreBooks => _paginationService.hasMore;

  /// Check if currently loading next page
  bool get isLoadingPage => isLoading.value;

  @override
  void onClose() {
    // Don't need to close pagination service as it's stateless
    super.onClose();
  }
}
