import 'package:book/core/constant/app_color.dart';
import 'package:book/feature/Chat/presentation/widget/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';

class BookDetailScreen extends StatefulWidget {
  final String bookId;
  final Map<String, dynamic> bookData;

  const BookDetailScreen({
    super.key,
    required this.bookId,
    required this.bookData,
  });

  static const String name = '/book_detail';

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late PageController _pageController;
  int _currentImageIndex = 0;
  bool _isFavorited = false;
  bool _isLoading = false;
  Map<String, dynamic> _sellerData = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _checkIfFavorited();
    _loadSellerData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _checkIfFavorited() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) return;

      final doc = await Supabase.instance.client
          .from('saved_books')
          .select()
          .eq('user_id', currentUser.id)
          .eq('book_id', widget.bookId)
          .maybeSingle();

      setState(() {
        _isFavorited = doc != null;
      });
    } catch (e) {
      print('Error checking favorite status: $e');
    }
  }

  // Future<void> _toggleFavorite() async {
  //   try {
  //     final currentUser = Supabase.instance.client.auth.currentUser;
  //     if (currentUser == null) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Please login to save favorites')),
  //       );
  //       return;
  //     }

  //     if (_isFavorited) {
  //       await Supabase.instance.client
  //           .from('saved_books')
  //           .delete()
  //           .eq('user_id', currentUser.id)
  //           .eq('book_id', widget.bookId);
  //     } else {
  //       await Supabase.instance.client.from('saved_books').insert({
  //         'user_id': currentUser.id,
  //         'book_id': widget.bookId,
  //         'book_name': widget.bookData['book_name'],
  //         'price': widget.bookData['price'],
  //         'image': (widget.bookData['images'] as List?)?.isNotEmpty == true
  //             ? widget.bookData['images'][0]
  //             : '',
  //         'saved_at': DateTime.now().toIso8601String(),
  //       });
  //     }

  //     setState(() {
  //       _isFavorited = !_isFavorited;
  //     });

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           _isFavorited
  //               ? '❤️ Added to favorites'
  //               : '💔 Removed from favorites',
  //         ),
  //         duration: const Duration(seconds: 2),
  //       ),
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
  //   }
  // }

  Future<void> _loadSellerData() async {
    try {
      final uid = widget.bookData['uid'];
      final doc = await Supabase.instance.client
          .from('Profile')
          .select()
          .eq('uid', uid)
          .maybeSingle();

      if (doc != null) {
        setState(() {
          _sellerData = doc;
        });
      }
    } catch (e) {
      print('Error loading seller data: $e');
    }
  }

  Future<void> _contactSeller() async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to contact seller')),
      );
      return;
    }

    try {
      // Create or get conversation
      final conversationId = '${currentUser.id}_${widget.bookData['uid']}';

      await Supabase.instance.client.from('conversations').upsert({
        'id': conversationId,
        'participants': [currentUser.id, widget.bookData['uid']],
        'last_message': 'Chat started',
        'last_updated': DateTime.now().toIso8601String(),
        'book_id': widget.bookId,
        'book_name': widget.bookData['book_name'],
      });

      // Navigate to chat screen
      Get.to(
        () => ChatScreen(
          receiverId: widget.bookData['uid'],
          receiverName: widget.bookData['seller_name'] ?? 'Seller',
          receiverImage: widget.bookData['seller_image'] ?? '',
          postData: widget.bookData,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> images = List<String>.from(
      widget.bookData['images'] ?? [],
    );
    final String bookName = widget.bookData['book_name'] ?? 'Unknown Book';
    final double price = (widget.bookData['price'] as num?)?.toDouble() ?? 0.0;
    // final String condition = widget.bookData['condition'] ?? 'Not specified';
    final String description = widget.bookData['description'] ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.backgroundColor,
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                // Image Carousel
                SliverAppBar(
                  expandedHeight: 380,
                  backgroundColor: AppColors.backgroundColor,
                  pinned: false,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      children: [
                        if (images.isNotEmpty)
                          PageView.builder(
                            controller: _pageController,
                            onPageChanged: (index) {
                              setState(() {
                                _currentImageIndex = index;
                              });
                            },
                            itemCount: images.length,
                            itemBuilder: (context, index) {
                              return Image.network(
                                images[index],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: AppColors.textSecondary.withValues(
                                      alpha: 0.2,
                                    ),
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      color: AppColors.textSecondary,
                                    ),
                                  );
                                },
                              );
                            },
                          )
                        else
                          Container(
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.2,
                            ),
                            child: const Icon(
                              Icons.image,
                              color: AppColors.textSecondary,
                              size: 80,
                            ),
                          ),
                        // Gradient overlay
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 80,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  AppColors.cardBackground.withOpacity(0.8),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Image indicators
                        if (images.length > 1)
                          Positioned(
                            bottom: 12,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                images.length,
                                (index) => AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  height: 6,
                                  width: _currentImageIndex == index ? 20 : 6,
                                  decoration: BoxDecoration(
                                    color: _currentImageIndex == index
                                        ? AppColors.primaryYellow
                                        : AppColors.textSecondary.withOpacity(
                                            0.5,
                                          ),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Favorite button

                        // Share button
                        Positioned(
                          top: 40,
                          right: 64,
                          child: GestureDetector(
                            onTap: () {
                              // TODO: Implement share functionality
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Share feature coming soon'),
                                ),
                              );
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.share,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and condition badge
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bookName,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Price
                        Text(
                          '৳ ${price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xffec6d13),
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Price Negotiable',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Description
                        const Text(
                          'Description',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          description,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // Bottom Action Buttons
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.of(context).padding.bottom,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.backgroundColor.withOpacity(0),
                      AppColors.backgroundColor.withOpacity(0.95),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.cardBackground.withOpacity(
                            0.15,
                          ),
                          foregroundColor: AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: AppColors.textSecondary.withOpacity(0.2),
                            ),
                          ),
                        ),
                        onPressed: _contactSeller,
                        icon: const Icon(Icons.message_outlined),
                        label: const Text(
                          'Message',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xffec6d13),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading
                            ? null
                            : () {
                                setState(() => _isLoading = true);
                              },
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Buy Now',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
