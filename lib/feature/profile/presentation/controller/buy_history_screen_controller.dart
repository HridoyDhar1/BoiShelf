import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import 'package:book/core/service/pagination_service.dart';

DateTime? _parseDateTime(dynamic value) {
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

class PurchaseRecord {
  final String id;
  final String bookTitle;
  final double price;
  final String buyerName;
  final DateTime purchaseDate;
  final String status; // 'pending', 'delivered', 'returned'
  final Map<String, dynamic> rawData;

  PurchaseRecord.fromMap(String docId, Map<String, dynamic> data)
    : id = docId,
      bookTitle = data['bookTitle'] ?? data['book_name'] ?? 'Unknown',
      price = (data['price'] as num?)?.toDouble() ?? 0.0,
      buyerName = data['buyerName'] ?? data['buyer_name'] ?? 'Unknown',
      purchaseDate = _parseDateTime(data['purchase_date']) ?? DateTime.now(),
      status = data['status'] ?? 'pending',
      rawData = data;
}

/// Buy History Screen Controller
/// Efficiently paginates purchase history instead of loading all purchases
class BuyHistoryScreenController extends GetxController {
  final RxList<PurchaseRecord> purchases = <PurchaseRecord>[].obs;
  final RxBool isLoading = false.obs;
  final RxString filterType = 'All'.obs;
  final RxList<String> filterOptions = [
    'All',
    'Recent',
    'Oldest',
    'Pending',
    'Delivered',
  ].obs;

  late String currentUid;
  final _auth = Supabase.instance.client.auth;
  final _supabase = Supabase.instance.client;

  late PaginationService<PurchaseRecord> _paginationService;

  @override
  void onInit() {
    super.onInit();
    currentUid = _auth.currentUser?.id ?? '';
    if (currentUid.isNotEmpty) {
      _initializePaginationService();
      loadMorePurchases();
    }
  }

  /// Initialize pagination service for purchases
  void _initializePaginationService() {
    _paginationService = PaginationService<PurchaseRecord>(
      tablePath: 'purchases',
      converter: (snapshot) =>
          PurchaseRecord.fromMap(snapshot['id'] as String, snapshot),
      pageSize: 20,
      orderBy: 'purchase_date',
      descending: true,
      filters: {'user_id': currentUid},
    );
  }

  /// Load next page of purchases
  Future<void> loadMorePurchases() async {
    try {
      if (isLoading.value) return;

      isLoading.value = true;
      await _paginationService.loadNextPage();

      // Apply current filter
      _applyFilter();
    } catch (e) {
      print('Error loading purchases: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Change filter type and reload data
  Future<void> changeFilter(String newFilter) async {
    filterType.value = newFilter;
    await resetPurchases();
  }

  /// Reset pagination and reload with filter
  Future<void> resetPurchases() async {
    try {
      isLoading.value = true;
      _paginationService.reset();
      await _paginationService.loadNextPage();
      _applyFilter();
    } catch (e) {
      print('Error resetting purchases: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Apply current filter to purchases
  void _applyFilter() {
    final allPurchases = _paginationService.items;

    List<PurchaseRecord> filtered = allPurchases;

    switch (filterType.value) {
      case 'Recent':
        // Already sorted by date descending
        filtered = allPurchases;
        break;
      case 'Oldest':
        filtered = List<PurchaseRecord>.from(allPurchases.reversed);
        break;
      case 'Pending':
        filtered = allPurchases.where((p) => p.status == 'pending').toList();
        break;
      case 'Delivered':
        filtered = allPurchases.where((p) => p.status == 'delivered').toList();
        break;
      default: // 'All'
        filtered = allPurchases;
    }

    purchases.value = filtered;
  }

  /// Get total purchase count
  Future<int> getPurchaseCount() async {
    try {
      final response = await _supabase
          .from('purchases')
          .select('id')
          .eq('user_id', currentUid);
      return (response as List).length;
    } catch (e) {
      print('Error getting purchase count: $e');
      return 0;
    }
  }

  /// Get total spent
  Future<double> getTotalSpent() async {
    try {
      final snapshot = await _supabase
          .from('purchases')
          .select('price')
          .eq('user_id', currentUid);

      double total = 0;
      for (var doc in snapshot as List) {
        final price = (doc['price'] as num?)?.toDouble() ?? 0.0;
        total += price;
      }
      return total;
    } catch (e) {
      print('Error getting total spent: $e');
      return 0.0;
    }
  }

  /// Check if has more purchases to load
  bool get hasMorePurchases => _paginationService.hasMore;

  @override
  void onClose() {
    super.onClose();
  }
}
