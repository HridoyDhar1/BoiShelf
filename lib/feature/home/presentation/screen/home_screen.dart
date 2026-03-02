import 'package:book/core/constant/app_color.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:math' as math;

import '../../../explore/data/model/book_model.dart';
import '../../../explore/presentation/screen/book_details_screen.dart';
import '../../data/model/seller_model.dart';
import '../widget/top_seller.dart';
import '../../../../core/widget/shimmer_loading.dart';

// ─────────────────────────────────────────────
//  SWIPE DIRECTION ENUM
// ─────────────────────────────────────────────
enum SwipeDirection { left, right, none }

// ─────────────────────────────────────────────
//  SWIPEABLE CARD WIDGET  (self-contained physics)
// ─────────────────────────────────────────────
class SwipeableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;
  final bool isTopCard;

  const SwipeableCard({
    super.key,
    required this.child,
    required this.onSwipeLeft,
    required this.onSwipeRight,
    required this.isTopCard,
  });

  @override
  State<SwipeableCard> createState() => _SwipeableCardState();
}

class _SwipeableCardState extends State<SwipeableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Offset _dragOffset = Offset.zero;
  Offset _startPosition = Offset.zero;
  bool _isDragging = false;

  static const double _swipeThreshold = 100.0;
  static const double _rotationFactor = 0.0008; // subtler rotation

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _rotation => _dragOffset.dx * _rotationFactor;

  void _onPanStart(DragStartDetails details) {
    if (!widget.isTopCard) return;
    _startPosition = details.globalPosition;
    _isDragging = true;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!widget.isTopCard) return;
    if (!mounted) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!widget.isTopCard) return;
    _isDragging = false;

    final velocity = details.velocity.pixelsPerSecond;
    final shouldSwipeRight =
        _dragOffset.dx > _swipeThreshold ||
        (velocity.dx > 600 && _dragOffset.dx > 0);
    final shouldSwipeLeft =
        _dragOffset.dx < -_swipeThreshold ||
        (velocity.dx < -600 && _dragOffset.dx < 0);

    if (shouldSwipeRight) {
      _animateOut(SwipeDirection.right);
    } else if (shouldSwipeLeft) {
      _animateOut(SwipeDirection.left);
    } else {
      _snapBack();
    }
  }

  void _animateOut(SwipeDirection direction) {
    if (!mounted) return;

    final screenWidth = MediaQuery.of(context).size.width;
    final targetX = direction == SwipeDirection.right
        ? screenWidth * 1.5
        : -screenWidth * 1.5;

    // Use a simple tween animation for the fly-out
    final startOffset = _dragOffset;
    final endOffset = Offset(targetX, _dragOffset.dy + 100);

    final animation = Tween<Offset>(
      begin: startOffset,
      end: endOffset,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.reset();
    animation.addListener(() {
      if (mounted) {
        setState(() {
          _dragOffset = animation.value;
        });
      }
    });

    _controller
        .animateTo(1.0, duration: const Duration(milliseconds: 350))
        .then((_) {
          if (!mounted) return;
          if (direction == SwipeDirection.right) {
            widget.onSwipeRight();
          } else {
            widget.onSwipeLeft();
          }
          if (mounted) {
            setState(() {
              _dragOffset = Offset.zero;
            });
          }
        });
  }

  void _snapBack() {
    if (!mounted) return;

    final startOffset = _dragOffset;
    final animation = Tween<Offset>(
      begin: startOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.reset();
    animation.addListener(() {
      if (mounted) {
        setState(() {
          _dragOffset = animation.value;
        });
      }
    });

    _controller.animateTo(1.0, duration: const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isTopCard) {
      return widget.child;
    }

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _dragOffset,
        child: Transform.rotate(
          angle: _rotation,
          alignment: const Alignment(0, 0.5),
          child: Stack(
            children: [
              widget.child,
              // LIKE overlay - REMOVED
              // (overlay text hidden)
              // NOPE overlay - REMOVED
              // (overlay text hidden)
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  HOME SCREEN
// ─────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String name = '/home_screen';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ---------------- TOP SELLERS ----------------
  List<SellerModel> topSellers = [];

  final currentUid = Supabase.instance.client.auth.currentUser!.id;

  // Card stack state
  int _currentIndex = 0;
  List<dynamic> _books = [];

  // Bookmarked books set
  Set<String> bookmarkedBooks = {};
  bool isLoadingBookmarks = true;

  // ---------------- CHATBOT ----------------
  final List<Map<String, dynamic>> chatMessages = [
    {"text": "Which book do you need?", "isUser": false, "books": <dynamic>[]},
  ];
  final TextEditingController chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();

  List<dynamic> cachedBooks = [];
  bool isSearching = false;
  List<dynamic> searchResults = [];
  String? lastSearchQuery;

  @override
  void initState() {
    super.initState();
    _loadBooksCache();
    _loadBookmarks();
    _loadTopSellers();
  }

  Future<void> _loadBookmarks() async {
    try {
      final response = await Supabase.instance.client
          .from('saved_books')
          .select('book_id')
          .eq('user_id', currentUid);

      if (!mounted) return;
      setState(() {
        bookmarkedBooks = (response as List)
            .map((item) => item['book_id'] as String)
            .toSet();
        isLoadingBookmarks = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingBookmarks = false;
        bookmarkedBooks = {};
      });
    }
  }

  Future<void> _toggleBookmark(String bookId, String bookName) async {
    try {
      if (bookmarkedBooks.contains(bookId)) {
        await Supabase.instance.client
            .from('saved_books')
            .delete()
            .eq('user_id', currentUid)
            .eq('book_id', bookId);
        if (!mounted) return;
        setState(() {
          bookmarkedBooks.remove(bookId);
        });
        _showSnack('Removed from saved items');
      } else {
        await Supabase.instance.client.from('saved_books').insert({
          'user_id': currentUid,
          'book_id': bookId,
          'book_name': bookName,
          'saved_at': DateTime.now().toIso8601String(),
        });
        if (!mounted) return;
        setState(() {
          bookmarkedBooks.add(bookId);
        });
        _showSnack('Added to saved items');
      }
    } catch (e) {
      print('ERROR toggling bookmark: $e');
      _showSnack('Error: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _loadTopSellers() async {
    try {
      final booksResponse = await Supabase.instance.client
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
          final userResponse = await Supabase.instance.client
              .from('user_profiles')
              .select()
              .eq('user_id', entry.key)
              .maybeSingle();

          if (userResponse != null) {
            sellers.add(
              SellerModel(
                name: userResponse['name'] ?? 'Unknown',
                earning: entry.value.toDouble(),
                avatarPath: userResponse['image_url'] ?? '',
                booksCount: entry.value,
                uid: entry.key,
              ),
            );
          }
        } catch (_) {}
      }

      sellers.sort((a, b) => b.booksCount.compareTo(a.booksCount));
      if (!mounted) return;
      setState(() => topSellers = sellers.take(6).toList());
    } catch (e) {
      if (!mounted) return;
      setState(() => topSellers = []);
    }
  }

  Future<void> _loadBooksCache() async {
    try {
      final response = await Supabase.instance.client
          .from('books')
          .select()
          .limit(300);
      if (!mounted) return;
      setState(
        () => cachedBooks = (response as List).cast<Map<String, dynamic>>(),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => cachedBooks = []);
    }
  }

  // ──── SWIPE HANDLERS ────
  void _onSwipeLeft() {
    try {
      if (_books.isEmpty || _currentIndex >= _books.length) return;

      final book = _books[_currentIndex];
      final bookId = book['id'] as String? ?? '';

      print('DEBUG: Swiping left - saving bookmark for: $bookId');

      _toggleBookmark(bookId, book['book_name'] ?? '');
      if (!mounted) return;

      // Move to next card
      setState(() {
        _currentIndex = (_currentIndex + 1) % _books.length;
      });
    } catch (e) {
      print('ERROR in _onSwipeLeft: $e');
    }
  }

  void _onSwipeRight() {
    try {
      if (_books.isEmpty || _currentIndex >= _books.length) {
        print('DEBUG: Books empty or index out of range');
        return;
      }

      final book = _books[_currentIndex];
      final bookId = book['id'] as String? ?? '';
      final bookData = book as Map<String, dynamic>;

      print('DEBUG: Swiping right - navigating to book details: $bookId');

      try {
        final bookModel = Book.fromMap(bookData, bookId);

        // Navigate to details screen
        Get.to(
          () => BookDetailsScreen(book: bookModel, bookData: bookData),
          preventDuplicates: false,
        );

        // Move to next card after delay
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!mounted) return;
          setState(() {
            _currentIndex = (_currentIndex + 1) % _books.length;
          });
        });
      } catch (e) {
        print('ERROR converting book: $e');
      }
    } catch (e) {
      print('ERROR in _onSwipeRight: $e');
    }
  }

  // ──── SEARCH ────
  Future<List<dynamic>> searchBooks(String bookName) async {
    final query = bookName.toLowerCase().trim();
    if (query.isEmpty) return [];

    List<dynamic> booksToSearch = cachedBooks.isNotEmpty
        ? cachedBooks
        : await _fetchBooksForSearch();

    final filtered = <dynamic>[];
    for (var book in booksToSearch) {
      final title = (book['book_name'] ?? '').toString().toLowerCase();
      if (title.contains(query)) filtered.add(book);
      if (filtered.length >= 20) break;
    }

    filtered.sort((a, b) {
      final aT = a['book_name'].toString().toLowerCase();
      final bT = b['book_name'].toString().toLowerCase();
      if (aT == query) return -1;
      if (bT == query) return 1;
      if (aT.startsWith(query) && !bT.startsWith(query)) return -1;
      if (!aT.startsWith(query) && bT.startsWith(query)) return 1;
      return 0;
    });

    return filtered;
  }

  Future<List<dynamic>> _fetchBooksForSearch() async {
    try {
      return (await Supabase.instance.client.from('books').select().limit(200))
          as List<dynamic>;
    } catch (_) {
      return [];
    }
  }

  bool _isPriceFilter(String msg) => RegExp(
    r'cheap|low price|lowest|least expensive|cheapest|budget|minimum price|afford',
    caseSensitive: false,
  ).hasMatch(msg);

  bool _isExpensiveFilter(String msg) => RegExp(
    r'expensive|high price|highest|premium|luxury|maximum price',
    caseSensitive: false,
  ).hasMatch(msg);

  List<dynamic> _sortBooksByPrice(
    List<dynamic> books, {
    bool ascending = true,
  }) {
    final sorted = List<dynamic>.from(books);
    sorted.sort((a, b) {
      final pA = (a as Map)['price'] ?? 0;
      final pB = (b as Map)['price'] ?? 0;
      return ascending
          ? (pA as num).compareTo(pB as num)
          : (pB as num).compareTo(pA as num);
    });
    return sorted;
  }

  void _sendMessage() async {
    if (chatController.text.isEmpty) return;
    final userMessage = chatController.text.trim();

    if (!mounted) return;
    setState(() {
      chatMessages.add({
        "text": userMessage,
        "isUser": true,
        "books": <dynamic>[],
      });
      isSearching = true;
    });
    chatController.clear();
    _scrollToBottom();

    if (_isPriceFilter(userMessage) || _isExpensiveFilter(userMessage)) {
      if (searchResults.isNotEmpty) {
        final isAsc = _isPriceFilter(userMessage);
        final sorted = _sortBooksByPrice(searchResults, ascending: isAsc);
        if (!mounted) return;
        setState(() {
          isSearching = false;
          chatMessages.add({
            "text": isAsc
                ? "Sorted by price (cheapest first):"
                : "Sorted by price (most expensive first):",
            "isUser": false,
            "books": sorted,
          });
        });
        _scrollToBottom();
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      chatMessages.add({
        "text": "Searching...",
        "isUser": false,
        "isLoading": true,
        "books": <dynamic>[],
      });
    });
    _scrollToBottom();

    final results = await searchBooks(userMessage);

    if (!mounted) return;
    setState(() {
      if (chatMessages.isNotEmpty &&
          (chatMessages.last['isLoading'] ?? false)) {
        chatMessages.removeLast();
      }
      searchResults = results;
      lastSearchQuery = userMessage;
      isSearching = false;

      chatMessages.add({
        "text": results.isEmpty
            ? "Sorry, no books found. Try another name!"
            : "Found ${results.length} book(s):",
        "isUser": false,
        "books": results,
      });
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openChatbot() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xffF7FAFF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xffec6d13),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "📚 BookBot",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    controller: _chatScrollController,
                    itemCount: chatMessages.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      final msg = chatMessages[index];
                      final isUser = msg['isUser'] as bool;
                      final text = msg['text'] as String;
                      final isLoading = msg['isLoading'] ?? false;
                      final books = (msg['books'] as List<dynamic>?) ?? [];

                      return Column(
                        children: [
                          Align(
                            alignment: isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.all(12),
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.75,
                              ),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? const Color(0xffec6d13)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(16)
                                    .copyWith(
                                      bottomRight: isUser
                                          ? const Radius.circular(4)
                                          : null,
                                      bottomLeft: !isUser
                                          ? const Radius.circular(4)
                                          : null,
                                    ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: isLoading
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.grey[600]!,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Searching...',
                                          style: TextStyle(
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      text,
                                      style: TextStyle(
                                        color: isUser
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                            ),
                          ),
                          if (books.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                children: List.generate(books.length, (bi) {
                                  final bookData =
                                      books[bi] as Map<String, dynamic>;
                                  final images = List<String>.from(
                                    bookData['image_urls'] ?? [],
                                  );
                                  final title =
                                      bookData['book_name'] ?? 'Unknown';
                                  final price =
                                      bookData['price']?.toString() ?? '0';

                                  return GestureDetector(
                                    onTap: () {
                                      final bookModel = Book(
                                        id: bookData['id'] ?? '',
                                        bookName: bookData['book_name'] ?? '',
                                        price:
                                            (bookData['price'] as num?)
                                                ?.toDouble() ??
                                            0.0,
                                        description:
                                            bookData['description'] ?? '',
                                        imageUrls: images,
                                        condition: bookData['condition'] ?? '',
                                        category: bookData['category'] ?? '',
                                        location: bookData['location'] ?? '',
                                        sellerId: bookData['uid'],
                                        sellerName: bookData['seller_name'],
                                        sellerImage: bookData['seller_image'],
                                      );
                                      Navigator.pop(context);
                                      Get.to(
                                        () => BookDetailsScreen(
                                          book: bookModel,
                                          bookData: bookData,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.06,
                                            ),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: images.isNotEmpty
                                                ? Image.network(
                                                    images[0],
                                                    width: 60,
                                                    height: 80,
                                                    fit: BoxFit.cover,
                                                  )
                                                : Container(
                                                    width: 60,
                                                    height: 80,
                                                    color: Colors.grey[300],
                                                    child: const Icon(
                                                      Icons.book,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  title,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '৳ $price',
                                                  style: const TextStyle(
                                                    color: Color(0xffec6d13),
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: chatController,
                          style: const TextStyle(color: Colors.black87),
                          decoration: InputDecoration(
                            hintText: "Search for a book...",
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            fillColor: Colors.white,
                            filled: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: (_) {
                            _sendMessage();
                            setModalState(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          _sendMessage();
                          setModalState(() {});
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xffec6d13),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      floatingActionButton: FloatingActionButton(
        heroTag: 'home_fab',
        onPressed: _openChatbot,
        backgroundColor: AppColors.primaryYellow,
        child: const Icon(Icons.smart_toy, color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Top Sellers',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TopSeller(sellers: topSellers),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Card Stack ──
            Expanded(
              child: StreamBuilder<List<dynamic>>(
                stream: Supabase.instance.client
                    .from('books')
                    .stream(primaryKey: ['id'])
                    .order('created_at', ascending: false),
                builder: (context, snapshot) {
                  // Show shimmer loading while waiting for data
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Show 2-3 shimmer card placeholders
                                ShimmerBookCard(height: 500, width: 320),
                                Transform.translate(
                                  offset: const Offset(0, 12),
                                  child: Transform.scale(
                                    scale: 0.95,
                                    alignment: Alignment.topCenter,
                                    child: ShimmerBookCard(
                                      height: 500,
                                      width: 320,
                                    ),
                                  ),
                                ),
                                Transform.translate(
                                  offset: const Offset(0, 24),
                                  child: Transform.scale(
                                    scale: 0.90,
                                    alignment: Alignment.topCenter,
                                    child: ShimmerBookCard(
                                      height: 500,
                                      width: 320,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    );
                  }

                  // Show error or empty state
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.library_books,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text('No books available'),
                        ],
                      ),
                    );
                  }

                  // Check for error
                  if (snapshot.hasError) {
                    print('ERROR loading books: ${snapshot.error}');
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text('Error: ${snapshot.error}'),
                        ],
                      ),
                    );
                  }

                  // Actual data loaded
                  _books = snapshot.data!;
                  if (_currentIndex >= _books.length) _currentIndex = 0;

                  return Column(
                    children: [
                      // ── Stack Area ──
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: _buildCardStack(_books),
                        ),
                      ),

                      // ── Swipe Hint ──
                      _buildSwipeHint(),

                      const SizedBox(height: 12),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCardStack(List<dynamic> books) {
    final cardCount = math.min(3, books.length);
    final List<Widget> cards = [];

    // Build back cards first (they appear underneath)
    for (int i = cardCount - 1; i >= 0; i--) {
      final actualIndex = (_currentIndex + i) % books.length;
      final bookData = books[actualIndex] as Map<String, dynamic>;
      final bookId = bookData['id'] as String? ?? '';
      final book = Book.fromMap(bookData, bookId);

      // Scale + translate for stacked effect
      final scale = 1.0 - (i * 0.05);
      final translateY = i * 12.0;

      final card = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Transform.scale(
          scale: scale,
          alignment: Alignment.topCenter,
          child: Transform.translate(
            offset: Offset(0, translateY),
            child: SwipeableCard(
              key: ValueKey('${bookId}_$i'),
              isTopCard: i == 0,
              onSwipeLeft: _onSwipeLeft,
              onSwipeRight: _onSwipeRight,
              child: _buildCardContent(context, book, bookData, bookId),
            ),
          ),
        ),
      );

      cards.add(card);
    }

    return cards;
  }

  Widget _buildSwipeHint() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.green[400],
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                'Swipe to save',
                style: TextStyle(
                  color: Colors.green[400],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                'Swipe to view',
                style: TextStyle(
                  color: Colors.blue[400],
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.blue[400],
                size: 14,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardContent(
    BuildContext context,
    Book book,
    Map<String, dynamic> data,
    String bookId,
  ) {
    final price = data['price']?.toString() ?? 'N/A';
    final images = data['image_urls'] as List<dynamic>? ?? [];
    final imageUrl = images.isNotEmpty ? images.first as String : '';
    final isBookmarked = bookmarkedBooks.contains(bookId);
    final condition = (data['condition'] ?? 'Good') as String;
    final location = (data['location'] ?? 'Near you') as String;

    return SizedBox(
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Container(color: Colors.grey[800]),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Colors.grey[800]!, Colors.grey[600]!],
                        ),
                      ),
                      child: const Icon(
                        Icons.book,
                        size: 80,
                        color: Colors.white30,
                      ),
                    ),

              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.45, 1.0],
                    colors: [
                      Colors.black.withOpacity(0.0),
                      Colors.black.withOpacity(0.05),
                      Colors.black.withOpacity(0.92),
                    ],
                  ),
                ),
              ),

              // Top row: condition badge + bookmark
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Condition chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white30),
                      ),
                      child: Text(
                        condition.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    // Bookmark
                    GestureDetector(
                      onTap: () => _toggleBookmark(bookId, book.bookName),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isBookmarked
                              ? Colors.yellow[600]!.withOpacity(0.9)
                              : Colors.black45,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isBookmarked
                                ? Colors.yellow[600]!
                                : Colors.white30,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          isBookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          color: isBookmarked ? Colors.white : Colors.white70,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom info
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title
                      Text(
                        book.bookName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Price row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '৳ $price',
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.orange[300],
                                  height: 1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on,
                                    color: Colors.grey[400],
                                    size: 14,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    location.length > 25
                                        ? '${location.substring(0, 25)}…'
                                        : location,
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
