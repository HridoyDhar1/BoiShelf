import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:book/core/constant/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../explore/data/model/book_model.dart';
import '../../../explore/presentation/screen/book_details_screen.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUid = Supabase.instance.client.auth.currentUser!.id;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'My Listings',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Container(
        color: AppColors.backgroundColor,
        child: StreamBuilder<List<dynamic>>(
          stream: Supabase.instance.client
              .from('books')
              .stream(primaryKey: ['id'])
              .eq('seller_id', currentUid)
              .order('created_at', ascending: false),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryYellow,
                ),
              );
            }

            final books = snapshot.data ?? [];

            if (books.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 64,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No listings yet',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.6,
              ),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index] as Map<String, dynamic>;
                final bookId = book['id'] ?? '';
                final images = List<String>.from(book['image_urls'] ?? []);
                final title = book['book_name'] ?? 'Unknown';
                final price = book['price']?.toString() ?? '0';
                final isSold = book['is_sold'] ?? false;

                return Stack(
                  children: [
                    GestureDetector(
                      onTap: !isSold
                          ? () {
                              final bookModel = Book(
                                id: bookId,
                                bookName: book['book_name'] ?? '',
                                price:
                                    (book['price'] as num?)?.toDouble() ?? 0.0,
                                description: book['description'] ?? '',
                                imageUrls: images,
                                condition: book['condition'] ?? '',
                                category: book['category'] ?? '',
                                location: book['location'] ?? '',
                                sellerId: book['seller_id'],
                                sellerName: book['seller_name'],
                                sellerImage: book['seller_image'],
                                isSold: isSold,
                              );
                              Get.to(
                                () => BookDetailsScreen(
                                  book: bookModel,
                                  bookData: book,
                                ),
                              );
                            }
                          : null,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey[100]!,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(12),
                              ),
                              child: images.isNotEmpty
                                  ? Image.network(
                                      images[0],
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      cacheWidth: 300,
                                      cacheHeight: 280,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return Container(
                                              height: 140,
                                              color: Colors.grey[800],
                                              child: const Icon(
                                                Icons.broken_image,
                                                color: Colors.white54,
                                              ),
                                            );
                                          },
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                            if (loadingProgress == null)
                                              return child;
                                            return Container(
                                              height: 140,
                                              color: Colors.grey[800],
                                              child: const Center(
                                                child: SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: CircularProgressIndicator(
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                          Color
                                                        >(Colors.white54),
                                                    strokeWidth: 2,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                    )
                                  : Container(
                                      height: 140,
                                      color: Colors.grey[800],
                                      child: const Icon(
                                        Icons.image,
                                        color: Colors.white54,
                                      ),
                                    ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '৳ $price',
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Sold overlay badge
                    if (isSold)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.black.withOpacity(0.6),
                          ),
                          child: const Center(
                            child: Text(
                              'SOLD',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Mark as Sold/Unsold button
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          _toggleSoldStatus(bookId, isSold);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSold
                                ? const Color(0xFF4CAF50)
                                : const Color(0xFFFF6B6B),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isSold ? Icons.done : Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _toggleSoldStatus(String bookId, bool currentSoldStatus) {
    Supabase.instance.client
        .from('books')
        .update({'is_sold': !currentSoldStatus})
        .eq('id', bookId)
        .then((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                currentSoldStatus ? 'Marked as available' : 'Marked as sold',
              ),
            ),
          );
        })
        .catchError((error) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $error')));
        });
  }
}
