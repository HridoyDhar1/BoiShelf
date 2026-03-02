import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import 'package:book/core/service/firestore_aggregation_service.dart';
import 'package:book/core/service/cache_service.dart';

/// Profile Screen Controller
/// Efficiently loads user data and stats without N+1 queries
class ProfileScreenController extends GetxController {
  final _supabase = Supabase.instance.client;
  final _auth = Supabase.instance.client.auth;
  final _aggregationService = FirestoreAggregationService();
  final _cacheService = CacheService();

  late String currentUid;

  // User data
  final Rx<Map<String, dynamic>?> userDoc = Rx<Map<String, dynamic>?>(null);
  final RxString userName = ''.obs;
  final RxString userEmail = ''.obs;
  final RxString userLocation = ''.obs;
  final RxString profileImage = ''.obs;

  // Stats
  final RxInt myListingsCount = 0.obs;
  final RxInt savedItemsCount = 0.obs;
  final RxInt purchaseHistoryCount = 0.obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isLoadingStats = false.obs;

  static const String _profileCacheKey = 'profile_';
  static const Duration _cacheExpiry = Duration(minutes: 5);

  @override
  void onInit() {
    super.onInit();
    currentUid = _auth.currentUser?.id ?? '';
    if (currentUid.isNotEmpty) {
      loadProfileData();
      loadUserStats();
    }
  }

  /// Load user profile data efficiently
  Future<void> loadProfileData() async {
    try {
      isLoading.value = true;

      // Check cache first
      final cacheKey = '$_profileCacheKey$currentUid';
      final cached = _cacheService.get<Map<String, dynamic>>(cacheKey);

      if (cached != null) {
        _populateUserData(cached);
        return;
      }

      // Fetch from Supabase
      final doc = await _supabase
          .from('user_profiles')
          .select()
          .eq('user_id', currentUid)
          .maybeSingle();

      if (doc != null) {
        _cacheService.put(cacheKey, doc, ttl: _cacheExpiry);
        _populateUserData(doc);
      }
    } catch (e) {
      print('Error loading profile data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Populate user data from snapshot
  void _populateUserData(Map<String, dynamic> data) {
    userName.value = data['name'] ?? 'User';
    userEmail.value = _auth.currentUser?.email ?? '';
    userLocation.value = data['location'] ?? 'Not specified';
    profileImage.value = data['image_url'] ?? 'https://via.placeholder.com/150';
  }

  /// Load user statistics efficiently using aggregation queries
  /// BEFORE: Multiple FutureBuilders, each doing independent queries = N+1 pattern
  /// AFTER: Parallel count queries = O(1) wait time
  Future<void> loadUserStats() async {
    try {
      if (currentUid.isEmpty) return;

      isLoadingStats.value = true;

      // Execute all count queries in parallel
      await Future.wait([
        _loadMyListingsCount(),
        _loadSavedItemsCount(),
        _loadPurchaseHistoryCount(),
      ]);
    } catch (e) {
      print('Error loading user stats: $e');
    } finally {
      isLoadingStats.value = false;
    }
  }

  /// Get my listings count using server-side count query
  Future<void> _loadMyListingsCount() async {
    try {
      final count = await _aggregationService.getDocumentCount(
        'books',
        whereField: 'uid',
        whereValue: currentUid,
      );
      myListingsCount.value = count;
    } catch (e) {
      print('Error loading listings count: $e');
    }
  }

  /// Get saved items count
  Future<void> _loadSavedItemsCount() async {
    try {
      final count = await _aggregationService.getDocumentCount(
        'saved_books',
        whereField: 'user_id',
        whereValue: currentUid,
      );
      savedItemsCount.value = count;
    } catch (e) {
      print('Error loading saved items count: $e');
    }
  }

  /// Get purchase history count
  Future<void> _loadPurchaseHistoryCount() async {
    try {
      final count = await _aggregationService.getDocumentCount(
        'purchases',
        whereField: 'user_id',
        whereValue: currentUid,
      );
      purchaseHistoryCount.value = count;
    } catch (e) {
      print('Error loading purchase history count: $e');
    }
  }

  /// Update user profile information
  Future<bool> updateProfile({
    String? name,
    String? location,
    String? profileImage,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (location != null) updates['location'] = location;
      if (profileImage != null) updates['image_url'] = profileImage;

      await _supabase
          .from('user_profiles')
          .update(updates)
          .eq('user_id', currentUid);

      // Clear cache after update
      _cacheService.remove('$_profileCacheKey$currentUid');

      // Reload profile
      await loadProfileData();

      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  /// Refresh profile and stats
  Future<void> refreshProfile() async {
    _cacheService.remove('$_profileCacheKey$currentUid');
    await Future.wait([loadProfileData(), loadUserStats()]);
  }

  @override
  void onClose() {
    super.onClose();
  }
}
