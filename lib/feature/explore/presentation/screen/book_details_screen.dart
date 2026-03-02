import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book/core/constant/app_color.dart';
import '../../data/model/book_model.dart';
import 'checkout_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;
  final Map<String, dynamic>? bookData;

  const BookDetailsScreen({super.key, required this.book, this.bookData});

  static const String name = "/book_details_screen";

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  late PageController _imagePageController;
  int _currentImageIndex = 0;
  late String currentUid;

  Map<String, dynamic> _sellerData = {};
  bool _isLoadingSellerData = true;

  List<Map<String, dynamic>> _sellerBooks = [];
  bool _isLoadingSellerBooks = true;

  @override
  void initState() {
    super.initState();
    _imagePageController = PageController(initialPage: 0);
    currentUid = Supabase.instance.client.auth.currentUser!.id;
    _loadSellerData();
    _loadSellerBooks();
  }

  Future<void> _loadSellerData() async {
    try {
      final sellerId = widget.book.sellerId;
      if (sellerId == null || sellerId.isEmpty) {
        setState(() {
          _isLoadingSellerData = false;
          _sellerData = {};
        });
        return;
      }

      // Try to get from user_profiles table first
      final userData = await Supabase.instance.client
          .from('user_profiles')
          .select()
          .eq('user_id', sellerId)
          .maybeSingle();

      if (userData != null) {
        setState(() {
          _sellerData = userData;
          _isLoadingSellerData = false;
        });
      } else {
        // Fallback to book data if Users collection doesn't have it
        setState(() {
          _isLoadingSellerData = false;
          _sellerData = {
            'name': widget.book.sellerName ?? 'Seller',
            'profileImage': widget.book.sellerImage,
            'location': widget.bookData?['location'] ?? '',
          };
        });
      }
    } catch (e) {
      print('Error loading seller data: $e');
      setState(() {
        _isLoadingSellerData = false;
        _sellerData = {
          'name': widget.book.sellerName ?? 'Seller',
          'profileImage': widget.book.sellerImage,
          'location': widget.bookData?['location'] ?? '',
        };
      });
    }
  }

  Future<void> _loadSellerBooks() async {
    try {
      final sellerId = widget.book.sellerId;
      print('DEBUG: Loading all books from seller: $sellerId');

      if (sellerId == null || sellerId.isEmpty) {
        print('DEBUG: No seller ID found');
        setState(() {
          _sellerBooks = [];
          _isLoadingSellerBooks = false;
        });
        return;
      }

      // Query all books from the same seller, excluding the current book
      final query = await Supabase.instance.client
          .from('books')
          .select()
          .eq('user_id', sellerId);

      print('DEBUG: Found ${(query as List).length} total books from this seller');

      if ((query as List).isNotEmpty) {
        final books = (query as List)
            .where(
              (doc) => (doc as Map<String, dynamic>)['id'] != widget.book.id,
            ) // Exclude current book
            .where((doc) => !(doc['is_sold'] ?? false)) // Exclude sold books
            .map((doc) {
              final data = doc as Map<String, dynamic>;
              return {
                'id': data['id'],
                'book_name': data['book_name'] ?? 'Unknown',
                'price': (data['price'] as num?)?.toDouble() ?? 0.0,
                'images': List<String>.from(data['image_urls'] ?? []),
                'condition': data['condition'] ?? 'Unknown',
                'category': data['category'] ?? widget.book.category,
                'description': data['description'] ?? '',
                'location': data['location'] ?? '',
                'uid': data['uid'] ?? '',
                'seller_name': data['seller_name'] ?? 'Seller',
                'seller_image': data['seller_image'] ?? '',
              };
            })
            .toList();

        print(
          'DEBUG: Loaded ${books.length} other books from this seller (excluding current + sold)',
        );

        setState(() {
          _sellerBooks = books;
          _isLoadingSellerBooks = false;
        });
      } else {
        print('DEBUG: No other books found from this seller');
        setState(() {
          _sellerBooks = [];
          _isLoadingSellerBooks = false;
        });
      }
    } catch (e) {
      print('Error loading seller books: $e');
      setState(() {
        _sellerBooks = [];
        _isLoadingSellerBooks = false;
      });
    }
  }

  void _openChat() {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to chat with seller')),
      );
      return;
    }

    if (widget.book.sellerId == null || widget.book.sellerId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seller information not available')),
      );
      return;
    }

    final sellerName =
        _sellerData['name'] ?? widget.book.sellerName ?? 'Seller';
    final sellerImage =
        _sellerData['profileImage'] ??
        _sellerData['profile_image'] ??
        widget.book.sellerImage ??
        '';

    Get.toNamed(
      '/chat_screen',
      arguments: {
        'receiverId': widget.book.sellerId,
        'receiverName': sellerName,
        'receiverImage': sellerImage,
        'postData':
            widget.bookData ??
            {
              'book_name': widget.book.bookName,
              'price': widget.book.price,
              'condition': widget.book.condition,
              'images': widget.book.imageUrls,
            },
      },
    );
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          // Header removed - buttons removed for full image view
          // Content
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Image Carousel
                Stack(
                  children: [
                    Container(
                      height: 450,
                      decoration: BoxDecoration(
                        color: AppColors.dividerColor,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                      ),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: widget.book.imageUrls.isNotEmpty
                          ? PageView.builder(
                              controller: _imagePageController,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentImageIndex = index;
                                });
                              },
                              itemCount: widget.book.imageUrls.length,
                              itemBuilder: (context, index) {
                                return ClipRRect(
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(16),
                                  ),
                                  child: Image.network(
                                    widget.book.imageUrls[index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: AppColors.dividerColor,
                                        child: const Icon(
                                          Icons.image,
                                          size: 60,
                                          color: AppColors.textLight,
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: AppColors.dividerColor,
                              child: const Icon(
                                Icons.image,
                                size: 60,
                                color: AppColors.textLight,
                              ),
                            ),
                    ),
                    // Premium/Sold Badge
                    Positioned(
                      top: 16,
                      right: 32,
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.book.isSold
                              ? AppColors.errorRed
                              : AppColors.primaryYellow,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Text(
                          widget.book.isSold ? 'SOLD' : 'PREMIUM',
                          style: TextStyle(
                            color: widget.book.isSold
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Image Dots
                if (widget.book.imageUrls.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        widget.book.imageUrls.length,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentImageIndex == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentImageIndex == index
                                ? AppColors.primaryYellow
                                : AppColors.borderColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                // Title and Details
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.book.bookName,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Condition: ${widget.book.condition} • Category: ${widget.book.category}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Price and Rating
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '৳ ${widget.book.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: AppColors.primaryYellow,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Negotiable',
                            style: TextStyle(
                              color: AppColors.textLight,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.successBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: AppColors.warningOrange,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '4.9',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(120 Reviews)',
                              style: TextStyle(
                                color: AppColors.textLight,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Seller Info
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.borderColor,
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: AppColors.dividerColor,
                                  shape: BoxShape.circle,
                                ),
                                child:
                                    _sellerData.isNotEmpty &&
                                        (_sellerData['image_url'] != null ||
                                            _sellerData['profileImage'] != null)
                                    ? ClipOval(
                                        child: Image.network(
                                          _sellerData['image_url'] ??
                                              _sellerData['profileImage'] ??
                                              '',
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return const Icon(
                                                  Icons.person,
                                                  color: AppColors.textLight,
                                                );
                                              },
                                        ),
                                      )
                                    : const Icon(
                                        Icons.person,
                                        color: AppColors.textLight,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            _sellerData['name'] ??
                                                widget.book.sellerName ??
                                                'Seller',
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.location_on,
                                          size: 12,
                                          color: AppColors.textLight,
                                        ),
                                        const SizedBox(width: 2),
                                        Expanded(
                                          child: Text(
                                            _sellerData['location'] ??
                                                widget.bookData?['location'] ??
                                                'Location not specified',
                                            style: const TextStyle(
                                              color: AppColors.textLight,
                                              fontSize: 12,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Response time: < 1 hour',
                                      style: TextStyle(
                                        color: AppColors.textLight,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: GestureDetector(
                            onTap: () {
                              // View profile
                            },
                            child: const Text(
                              'Profile',
                              style: TextStyle(
                                color: AppColors.accentTeal,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Description',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.book.description,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
      // Bottom Action Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          border: Border(
            top: BorderSide(color: AppColors.borderColor, width: 1),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Message and Buy Now Buttons
            Row(
              children: [
                // Message Button
                GestureDetector(
                  onTap: _openChat,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.dividerColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor,
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.message_outlined,
                      color: AppColors.textPrimary,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Buy Now Button
                Expanded(
                  child: GestureDetector(
                    onTap: widget.book.isSold
                        ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('This book has been sold'),
                              ),
                            );
                          }
                        : () {
                            try {
                              Get.to(
                                () => CheckoutScreen(
                                  book: widget.book,
                                  quantity: 1,
                                ),
                                preventDuplicates: false,
                              );
                            } catch (e) {
                              print('ERROR navigating to checkout: $e');
                            }
                          },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: widget.book.isSold
                            ? AppColors.textLight
                            : AppColors.primaryYellow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.book.isSold ? 'SOLD' : 'Buy Now',
                            style: TextStyle(
                              color: widget.book.isSold
                                  ? Colors.white
                                  : AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            widget.book.isSold
                                ? Icons.close
                                : Icons.arrow_forward,
                            color: widget.book.isSold
                                ? Colors.white
                                : AppColors.textPrimary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
