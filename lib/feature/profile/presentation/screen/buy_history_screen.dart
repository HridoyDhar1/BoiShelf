import 'package:book/core/constant/app_color.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class BuyHistoryScreen extends StatefulWidget {
  const BuyHistoryScreen({super.key});

  @override
  State<BuyHistoryScreen> createState() => _BuyHistoryScreenState();
}

class _BuyHistoryScreenState extends State<BuyHistoryScreen> {
  late String currentUid;
  late Future<List<dynamic>> purchasesFuture;
  String filterType = 'All'; // All, Recent, Oldest

  final List<String> filterOptions = ['All', 'Recent', 'Oldest'];

  @override
  void initState() {
    super.initState();
    currentUid = Supabase.instance.client.auth.currentUser!.id;
    _loadPurchases();
  }

  void _loadPurchases() {
    final currentUid = Supabase.instance.client.auth.currentUser?.id ?? '';
    purchasesFuture = Supabase.instance.client
        .from('purchases')
        .select()
        .eq('user_id', currentUid)
        .order('purchase_date', ascending: false);

    // Debug: Log the fetch
    purchasesFuture
        .then((snapshot) {
          print('DEBUG: Found ${snapshot.length} purchases');
          for (var doc in snapshot) {
            print('DEBUG: Purchase data - $doc');
          }
        })
        .catchError((e) {
          print('DEBUG: Error loading purchases - $e');
        });
  }

  @override
  Widget build(BuildContext context) {
    const Color accentColor = AppColors.primaryYellow;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.backgroundColor,
        child: Column(
          children: [
            // Custom App Bar
            Padding(
              padding: const EdgeInsets.only(
                top: 50,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Get.back(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const Text(
                    'Purchase History',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    child: PopupMenuButton<String>(
                      onSelected: (String value) {
                        setState(() {
                          filterType = value;
                        });
                      },
                      itemBuilder: (BuildContext context) => filterOptions
                          .map(
                            (option) => PopupMenuItem<String>(
                              value: option,
                              child: Text(option),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),

            // Purchase History List
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: purchasesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  }

                  if (!snapshot.hasData || (snapshot.data as List).isEmpty) {
                    return _buildEmptyState();
                  }

                  final purchases = (snapshot.data as List)
                      .cast<Map<String, dynamic>>()
                      .map((doc) => PurchaseItem.fromFirestore(doc))
                      .toList();

                  // Apply sorting
                  if (filterType == 'Oldest') {
                    purchases.sort(
                      (a, b) => a.purchaseDate.compareTo(b.purchaseDate),
                    );
                  } else {
                    purchases.sort(
                      (a, b) => b.purchaseDate.compareTo(a.purchaseDate),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    itemCount: purchases.length,
                    itemBuilder: (context, index) {
                      final purchase = purchases[index];
                      return _buildPurchaseCard(purchase, accentColor);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: Colors.white.withValues(alpha: 0.4),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No purchases yet',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Start buying books from BoiShelf\nto build your digital library',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () => Get.offAllNamed('/home_screen'),
            icon: const Icon(Icons.shopping_bag),
            label: const Text('Browse Books'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryYellow,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseCard(PurchaseItem purchase, Color accentColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Book Cover Image
                Container(
                  width: 80,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      purchase.bookImage,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[700],
                          child: const Icon(
                            Icons.menu_book,
                            color: Colors.white54,
                            size: 30,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                // Book Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        purchase.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'by ${purchase.author}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Price and Date Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '\$${purchase.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatDate(purchase.purchaseDate),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Status Badge
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.greenAccent.withValues(
                                  alpha: 0.5,
                                ),
                                width: 0.5,
                              ),
                            ),
                            child: const Text(
                              'Completed',
                              style: TextStyle(
                                color: Colors.greenAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }
}

class PurchaseItem {
  final String id;
  final String title;
  final String author;
  final String bookImage;
  final double price;
  final DateTime purchaseDate;
  final String sellerId;

  PurchaseItem({
    required this.id,
    required this.title,
    required this.author,
    required this.bookImage,
    required this.price,
    required this.purchaseDate,
    required this.sellerId,
  });

  factory PurchaseItem.fromFirestore(Map<String, dynamic> doc) {
    final data = doc /* already a Map */;

    return PurchaseItem(
      id: doc['id'] ?? '',
      title: data['title'] ?? 'Unknown Title',
      author: data['author'] ?? data['seller_name'] ?? 'Unknown Author',
      bookImage:
          data['book_image'] ??
          data['image'] ??
          'https://via.placeholder.com/150',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      purchaseDate: _parseDateTime(data['purchase_date']) ?? DateTime.now(),
      sellerId: data['seller_id'] ?? data['uid'] ?? '',
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }
}
