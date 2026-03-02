import 'package:book/core/constant/app_color.dart';
import 'package:book/core/config/app_environment.dart';
import 'package:book/feature/explore/presentation/widget/book_carousel.dart';
import 'package:book/feature/explore/presentation/screen/book_details_screen.dart';
import 'package:book/feature/pdf_features/controllers/pdf_audio_controller.dart';
import 'package:book/feature/pdf_features/controllers/pdf_notes_controller.dart';
import 'package:book/feature/pdf_features/services/pdf_api_client.dart';
import 'package:book/feature/pdf_features/widgets/pdf_upload_widget.dart';
import 'package:book/feature/pdf_features/widgets/feature_selection_dialog.dart';
import 'package:book/feature/pdf_features/widgets/audio_player_widget.dart';
import 'package:book/feature/pdf_features/widgets/notes_display_widget.dart';
import 'package:book/core/widget/shimmer_loading.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';

import '../../data/model/book_model.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  static const String name = "/explore_screen";

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final List<Book> historyBooks = [];
  final List<Map<String, dynamic>> chatMessages = [
    {"text": "Which book do you need?", "isUser": false, "books": <dynamic>[]},
  ];
  final TextEditingController chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  PageController? _carouselController;
  int _currentCarouselIndex = 0;
  Timer? _carouselTimer;

  // PDF Features
  late PDFApiClient pdfApiClient;
  late PDFAudioController audioController;
  late PDFNotesController notesController;
  String? currentPDFPath;
  String? currentPDFFileName;
  List<dynamic> searchResults = [];
  String? lastSearchQuery;

  // Search optimization
  List<dynamic> cachedBooks = [];
  bool isSearching = false;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _carouselController = PageController(initialPage: 0);
    // Initialize PDF services with environment-specific backend URL
    pdfApiClient = PDFApiClient(baseUrl: AppEnvironment.getBackendUrl());
    audioController = PDFAudioController(apiClient: pdfApiClient);
    notesController = PDFNotesController(apiClient: pdfApiClient);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoScroll();
      _loadBooksCache(); // Load books cache in background
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _carouselController?.dispose();
    chatController.dispose();
    _chatScrollController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _startAutoScroll() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_carouselController != null && _carouselController!.hasClients) {
        _carouselController!.nextPage(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _loadBooksCache() async {
    try {
      final response = await Supabase.instance.client
          .from('books')
          .select()
          .limit(300);

      if (mounted) {
        setState(() {
          cachedBooks = response as List<dynamic>;
        });
      }
    } catch (e) {
      print('Error loading books cache: $e');
    }
  }

  Future<List<dynamic>> searchBooks(String bookName) async {
    try {
      final searchQuery = bookName.toLowerCase().trim();

      if (searchQuery.isEmpty) {
        return [];
      }

      // If cache is empty, fetch from database
      List<dynamic> booksToSearch = cachedBooks.isNotEmpty
          ? cachedBooks
          : await _fetchBooksForSearch();

      // Fast client-side filtering with early termination
      final filteredBooks = <dynamic>[];
      for (var book in booksToSearch) {
        final bookData = book as Map<String, dynamic>;
        final bookTitle = (bookData['book_name'] ?? '')
            .toString()
            .toLowerCase();
        if (bookTitle.contains(searchQuery)) {
          filteredBooks.add(book);
        }
        // Limit results for faster display
        if (filteredBooks.length >= 20) break;
      }

      // Sort by relevance (fast sorting for limited results)
      if (filteredBooks.isNotEmpty) {
        filteredBooks.sort((a, b) {
          final aTitle = (a as Map<String, dynamic>)['book_name']
              .toString()
              .toLowerCase();
          final bTitle = (b as Map<String, dynamic>)['book_name']
              .toString()
              .toLowerCase();

          // Exact match first
          if (aTitle == searchQuery && bTitle != searchQuery) return -1;
          if (aTitle != searchQuery && bTitle == searchQuery) return 1;

          // Then starts with
          if (aTitle.startsWith(searchQuery) && !bTitle.startsWith(searchQuery))
            return -1;
          if (!aTitle.startsWith(searchQuery) && bTitle.startsWith(searchQuery))
            return 1;

          return 0;
        });
      }

      return filteredBooks;
    } catch (e) {
      print('Error searching books: $e');
      return [];
    }
  }

  Future<List<dynamic>> _fetchBooksForSearch() async {
    try {
      final response = await Supabase.instance.client
          .from('books')
          .select()
          .limit(200);
      return response as List<dynamic>;
    } catch (e) {
      print('Error fetching books for search: $e');
      return [];
    }
  }

  // Helper method to detect if user is asking about price
  bool _isPriceFilter(String message) {
    final lowerMessage = message.toLowerCase();
    return lowerMessage.contains('cheap') ||
        lowerMessage.contains('low price') ||
        lowerMessage.contains('lowest') ||
        lowerMessage.contains('least expensive') ||
        lowerMessage.contains('cheapest') ||
        lowerMessage.contains('budget') ||
        lowerMessage.contains('minimum price') ||
        lowerMessage.contains('afford');
  }

  // Helper method to detect if user is asking for expensive books
  bool _isExpensiveFilter(String message) {
    final lowerMessage = message.toLowerCase();
    return lowerMessage.contains('expensive') ||
        lowerMessage.contains('high price') ||
        lowerMessage.contains('highest') ||
        lowerMessage.contains('premium') ||
        lowerMessage.contains('luxury') ||
        lowerMessage.contains('maximum price');
  }

  // Sort books by price (low to high or high to low)
  List<dynamic> _sortBooksByPrice(
    List<dynamic> books, {
    bool ascending = true,
  }) {
    final sortedBooks = List<dynamic>.from(books);
    sortedBooks.sort((a, b) {
      final priceA = (a as Map<String, dynamic>)['price'] ?? 0;
      final priceB = (b as Map<String, dynamic>)['price'] ?? 0;
      return ascending
          ? (priceA as num).compareTo(priceB as num)
          : (priceB as num).compareTo(priceA as num);
    });
    return sortedBooks;
  }

  void _sendMessage() async {
    if (chatController.text.isEmpty) return;

    final userMessage = chatController.text.trim();

    setState(() {
      chatMessages.add({
        "text": userMessage,
        "isUser": true,
        "books": <Map<String, dynamic>>[],
      });
      isSearching = true;
    });

    chatController.clear();
    _scrollToBottom();

    // Check if user is asking for price filtering
    if (_isPriceFilter(userMessage) || _isExpensiveFilter(userMessage)) {
      if (searchResults.isNotEmpty) {
        // User is asking for price filter on previous search results
        final isAscending = _isPriceFilter(userMessage);
        final sortedResults = _sortBooksByPrice(
          searchResults,
          ascending: isAscending,
        );

        setState(() {
          isSearching = false;
          if (isAscending) {
            chatMessages.add({
              "text":
                  "Here are the books sorted by price (cheapest first) from your previous search:",
              "isUser": false,
              "books": sortedResults,
            });
          } else {
            chatMessages.add({
              "text":
                  "Here are the books sorted by price (most expensive first):",
              "isUser": false,
              "books": sortedResults,
            });
          }
        });

        _scrollToBottom();
        return;
      }
    }

    // Add loading indicator
    setState(() {
      chatMessages.add({
        "text": "Searching...",
        "isUser": false,
        "isLoading": true,
        "books": <Map<String, dynamic>>[],
      });
    });
    _scrollToBottom();

    // Search for books
    final results = await searchBooks(userMessage);

    setState(() {
      // Remove loading indicator
      if (chatMessages.isNotEmpty &&
          (chatMessages.last['isLoading'] ?? false)) {
        chatMessages.removeLast();
      }

      // Store search results to display in explore screen
      searchResults = results;
      lastSearchQuery = userMessage;
      isSearching = false;

      if (results.isEmpty) {
        chatMessages.add({
          "text":
              "Sorry, I couldn't find any books with that name. Try searching for another book!",
          "isUser": false,
          "books": <Map<String, dynamic>>[],
        });
      } else {
        chatMessages.add({
          "text": "Found ${results.length} book(s) matching your search:",
          "isUser": false,
          "books": results,
        });
      }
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
      backgroundColor: Color(0xffF7FAFF),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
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
                        color: Color(0xffec6d13),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Chat with BookBot",
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const Divider(color: Colors.grey),
                    Expanded(
                      child: ListView.builder(
                        controller: _chatScrollController,
                        itemCount: chatMessages.length,
                        padding: const EdgeInsets.all(8),
                        itemBuilder: (context, index) {
                          final message = chatMessages[index];
                          final isUser = message['isUser'] as bool;
                          final text = message['text'] as String;
                          final isLoading = message['isLoading'] ?? false;
                          final books =
                              (message['books'] as List<dynamic>?) ?? [];

                          return Column(
                            children: [
                              Align(
                                alignment: isUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isUser
                                        ? Color(0xffec6d13)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: isLoading
                                      ? SizedBox(
                                          width: 100,
                                          height: 30,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                        Color
                                                      >(Colors.white),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const Text(
                                                'Searching...',
                                                style: TextStyle(
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : Text(
                                          text,
                                          style: TextStyle(
                                            color: isUser
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                ),
                              ),
                              if (books.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    children: List.generate(books.length, (
                                      bookIndex,
                                    ) {
                                      final bookData =
                                          books[bookIndex]
                                              as Map<String, dynamic>;
                                      final images =
                                          bookData['image_urls'] ?? [];
                                      final title =
                                          bookData['book_name'] ?? 'Unknown';
                                      final price =
                                          bookData['price']?.toString() ?? '0';

                                      return GestureDetector(
                                        onTap: () {
                                          final bookModel = Book(
                                            id: bookData['id'] as String? ?? '',
                                            bookName:
                                                bookData['book_name'] ?? '',
                                            price:
                                                (bookData['price'] as num?)
                                                    ?.toDouble() ??
                                                0.0,
                                            description:
                                                bookData['description'] ?? '',
                                            imageUrls: List<String>.from(
                                              bookData['image_urls'] ?? [],
                                            ),
                                            condition:
                                                bookData['condition'] ?? '',
                                            category:
                                                bookData['category'] ?? '',
                                            location:
                                                bookData['location'] ?? '',
                                            sellerId: bookData['uid'],
                                            sellerName: bookData['seller_name'],
                                            sellerImage:
                                                bookData['seller_image'],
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
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: Colors.grey[100]!,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              images.isNotEmpty
                                                  ? ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            4,
                                                          ),
                                                      child: Image.network(
                                                        images[0],
                                                        width: 60,
                                                        height: 80,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    )
                                                  : Container(
                                                      width: 60,
                                                      height: 80,
                                                      color: Colors.grey[700],
                                                      child: const Icon(
                                                        Icons.image,
                                                        color: Colors.white54,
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
                                                        color: Colors.black,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '৳ $price',
                                                      style: const TextStyle(
                                                        color: Colors.red,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                              // Audio Player Widget
                              if (message['audioPlayer'] ?? false)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: AudioPlayerWidget(
                                    controller: audioController,
                                  ),
                                ),
                              // Notes Display Widget
                              if (message['notesDisplay'] ?? false)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: NotesDisplayWidget(
                                    controller: notesController,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          // PDF Upload Option
                          PDFUploadWidget(
                            onPDFSelected: (filePath) {
                              _handlePDFSelected(filePath, setModalState);
                            },
                          ),
                          const SizedBox(height: 8),
                          const Divider(color: Colors.grey),
                          const SizedBox(height: 8),
                          // Search Input
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: chatController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: const InputDecoration(
                                    hintText: "Type book name...",
                                    hintStyle: TextStyle(color: Colors.black),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(20),
                                      ),
                                      borderSide: BorderSide.none,
                                    ),
                                    fillColor: Colors.white,
                                    filled: true,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.send,
                                  color: Color(0xffec6d13),
                                ),
                                onPressed: () {
                                  _sendMessage();
                                  setModalState(() {});
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Handle PDF file selection
  void _handlePDFSelected(String filePath, StateSetter setModalState) async {
    // Extract filename
    final fileName = filePath.split('/').last;
    currentPDFPath = filePath;
    currentPDFFileName = fileName;

    // Show feature selection dialog
    showDialog(
      context: context,
      builder: (context) => FeatureSelectionDialog(
        pdfFileName: fileName,
        onFeatureSelected: (feature) {
          _onFeatureSelected(feature, setModalState);
        },
      ),
    );
  }

  /// Handle feature selection (Audio or Notes)
  void _onFeatureSelected(String feature, StateSetter setModalState) async {
    if (currentPDFPath == null) return;

    try {
      if (feature == 'audio') {
        // Start audio conversion
        _showAudioConversionOptions(setModalState);
      } else if (feature == 'notes') {
        // Start notes generation
        _showNotesGenerationOptions(setModalState);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  /// Show audio conversion options and start conversion
  void _showAudioConversionOptions(StateSetter setModalState) async {
    if (currentPDFPath == null) return;

    // Add loading message to chat
    setState(() {
      chatMessages.add({
        "text": "Converting PDF to audio...",
        "isUser": false,
        "isLoading": true,
        "books": <Map<String, dynamic>>[],
      });
    });
    _scrollToBottom();

    try {
      // Use default English language and 1.0 speed for now
      await audioController.convertPDFToAudio(
        pdfPath: currentPDFPath!,
        language: 'en',
        speedRate: 1.0,
      );

      // Update chat with audio player
      setState(() {
        // Remove loading message
        if (chatMessages.isNotEmpty &&
            (chatMessages.last['isLoading'] ?? false)) {
          chatMessages.removeLast();
        }

        chatMessages.add({
          "text": "Audio conversion complete!",
          "isUser": false,
          "audioPlayer": true,
          "books": <Map<String, dynamic>>[],
        });
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        // Remove loading message
        if (chatMessages.isNotEmpty &&
            (chatMessages.last['isLoading'] ?? false)) {
          chatMessages.removeLast();
        }

        chatMessages.add({
          "text": "Error converting PDF to audio: $e",
          "isUser": false,
          "books": <Map<String, dynamic>>[],
        });
      });
    }
  }

  /// Show notes generation options and start generation
  void _showNotesGenerationOptions(StateSetter setModalState) async {
    if (currentPDFPath == null) return;

    // Add loading message to chat
    setState(() {
      chatMessages.add({
        "text": "Generating notes from PDF...",
        "isUser": false,
        "isLoading": true,
        "books": <Map<String, dynamic>>[],
      });
    });
    _scrollToBottom();

    try {
      // Use default English language and medium detail level for now
      await notesController.generateNotesFromPDF(
        pdfPath: currentPDFPath!,
        language: 'en',
        detailLevel: 'medium',
      );

      // Update chat with notes display
      setState(() {
        // Remove loading message
        if (chatMessages.isNotEmpty &&
            (chatMessages.last['isLoading'] ?? false)) {
          chatMessages.removeLast();
        }

        chatMessages.add({
          "text": "Notes generated successfully!",
          "isUser": false,
          "notesDisplay": true,
          "books": <Map<String, dynamic>>[],
        });
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        // Remove loading message
        if (chatMessages.isNotEmpty &&
            (chatMessages.last['isLoading'] ?? false)) {
          chatMessages.removeLast();
        }

        chatMessages.add({
          "text": "Error generating notes: $e",
          "isUser": false,
          "books": <Map<String, dynamic>>[],
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.backgroundColor,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Featured Carousel Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: StreamBuilder<List<dynamic>>(
                    stream: Supabase.instance.client
                        .from('books')
                        .stream(primaryKey: ['id'])
                        .limit(10),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData ||
                          (snapshot.data as List).isEmpty) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            height: 280,
                            color: Colors.grey[300],
                            child: const Center(
                              child: Text('No books available'),
                            ),
                          ),
                        );
                      }

                      final books = snapshot.data ?? [];

                      return Column(children: [BookCarousel(books: books)]);
                    },
                  ),
                ),
                const SizedBox(height: 32),
                // Bestsellers or Search Results Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        searchResults.isNotEmpty
                            ? 'Search Results for "$lastSearchQuery"'
                            : 'Books',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (searchResults.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              searchResults = [];
                              lastSearchQuery = null;
                            });
                          },
                          child: const Text(
                            'Clear',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (isSearching)
                  // Shimmer Loading While Searching
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.50,
                          ),
                      itemCount: 6,
                      itemBuilder: (context, index) {
                        return const ShimmerGridItem(
                          height: 230,
                          borderRadius: 8.0,
                        );
                      },
                    ),
                  )
                else if (searchResults.isNotEmpty)
                  // Display Search Results
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 0.50,
                          ),
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        final book =
                            searchResults[index] as Map<String, dynamic>;
                        final List images = book['image_urls'] ?? [];

                        final String title = book['book_name'] ?? 'Unknown';
                        final String price = book['price']?.toString() ?? '0';

                        return GestureDetector(
                          onTap: () {
                            final bookModel = Book(
                              id: book['id'] ?? '',
                              bookName: book['book_name'] ?? '',
                              price: (book['price'] as num?)?.toDouble() ?? 0.0,
                              description: book['description'] ?? '',
                              imageUrls: List<String>.from(
                                book['image_urls'] ?? [],
                              ),
                              condition: book['condition'] ?? '',
                              category: book['category'] ?? '',
                              location: book['location'] ?? '',
                              sellerId: book['uid'],
                              sellerName: book['seller_name'],
                              sellerImage: book['seller_image'],
                            );
                            Get.to(
                              () => BookDetailsScreen(
                                book: bookModel,
                                bookData: book,
                              ),
                            );
                          },
                          child: Container(
                            height: 230,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                images.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          images[0],
                                          height: 140,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : Container(
                                        height: 140,
                                        width: double.infinity,
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.image,
                                          size: 40,
                                        ),
                                      ),
                                const SizedBox(height: 6),
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '৳ $price',
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  )
                else
                  // Display All Books (Bestsellers)
                  StreamBuilder<List<dynamic>>(
                    stream: Supabase.instance.client
                        .from('books')
                        .stream(primaryKey: ['id'])
                        .order('created_at', ascending: false),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 0.50,
                                ),
                            itemCount: 9,
                            itemBuilder: (context, index) {
                              return const ShimmerGridItem(
                                height: 230,
                                borderRadius: 8.0,
                              );
                            },
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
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

                      final books = snapshot.data as List<dynamic>;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 0.50,
                              ),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            final book = books[index] as Map<String, dynamic>;
                            final List images = book['image_urls'] ?? [];

                            final String title = book['book_name'] ?? 'Unknown';
                            final String price =
                                book['price']?.toString() ?? '0';

                            return GestureDetector(
                              onTap: () {
                                final bookModel = Book(
                                  id: book['id'] ?? '',
                                  bookName: book['book_name'] ?? '',
                                  price:
                                      (book['price'] as num?)?.toDouble() ??
                                      0.0,
                                  description: book['description'] ?? '',
                                  imageUrls: List<String>.from(
                                    book['image_urls'] ?? [],
                                  ),
                                  condition: book['condition'] ?? '',
                                  category: book['category'] ?? '',
                                  location: book['location'] ?? '',
                                  sellerId: book['uid'],
                                  sellerName: book['seller_name'],
                                  sellerImage: book['seller_image'],
                                );
                                Get.to(
                                  () => BookDetailsScreen(
                                    book: bookModel,
                                    bookData: book,
                                  ),
                                );
                              },
                              child: Container(
                                height: 230,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    images.isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            child: Image.network(
                                              images[0],
                                              height: 140,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        : Container(
                                            height: 140,
                                            width: double.infinity,
                                            color: Colors.grey[300],
                                            child: const Icon(
                                              Icons.image,
                                              size: 40,
                                            ),
                                          ),
                                    const SizedBox(height: 6),
                                    Flexible(
                                      child: Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '৳ $price',
                                      style: const TextStyle(
                                        color: Color(0xffec6d13),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'explore_fab',
        onPressed: _openChatbot,
        backgroundColor: Color(0xffec6d13),
        child: const Icon(Icons.smart_toy, color: Colors.white),
      ),
    );
  }
}
