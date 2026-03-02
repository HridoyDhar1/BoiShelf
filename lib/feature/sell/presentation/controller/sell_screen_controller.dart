import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:book/core/service/cache_service.dart';

/// Sell Screen Controller
/// Manages book creation, upload, and listing operations
class SellScreenController extends GetxController {
  final _supabase = Supabase.instance.client;
  final _auth = Supabase.instance.client.auth;
  final _cacheService = CacheService();
  final _logger = Logger();

  late String currentUid;

  // Form state
  final RxString bookName = ''.obs;
  final RxString description = ''.obs;
  final RxDouble price = 0.0.obs;
  final RxString category = ''.obs;
  final RxString condition = 'Good'.obs; // Good, Fair, Poor
  final RxList<String> imageUrls = <String>[].obs;
  final RxString selectedLanguage = 'English'.obs;

  // Upload state
  final RxBool isUploading = false.obs;
  final RxDouble uploadProgress = 0.0.obs;
  final RxString uploadStatus = ''.obs;
  final RxBool uploadSuccess = false.obs;

  // Available options
  final RxList<String> categories = <String>[
    'Fiction',
    'Non-Fiction',
    'Educational',
    'Technical',
    'Self-Help',
    'Biography',
    'History',
    'Science',
  ].obs;

  final RxList<String> languages = <String>[
    'English',
    'Bengali',
    'Hindi',
    'Urdu',
    'Other',
  ].obs;

  final RxList<String> conditions = <String>['Good', 'Fair', 'Poor'].obs;

  @override
  void onInit() {
    super.onInit();
    final user = _auth.currentUser;
    currentUid = user?.id ?? '';
  }

  /// Validate book data before upload
  bool validateBookData() {
    if (bookName.value.isEmpty) {
      uploadStatus.value = 'Book name is required';
      return false;
    }

    if (price.value <= 0) {
      uploadStatus.value = 'Price must be greater than 0';
      return false;
    }

    if (imageUrls.isEmpty) {
      uploadStatus.value = 'At least one image is required';
      return false;
    }

    return true;
  }

  /// Reset form for new listing
  void resetForm() {
    bookName.value = '';
    description.value = '';
    price.value = 0.0;
    condition.value = 'Good';
    imageUrls.clear();
    selectedLanguage.value = 'English';
    uploadProgress.value = 0.0;
    uploadStatus.value = '';
    uploadSuccess.value = false;
  }

  /// Upload book listing to Firestore
  Future<bool> uploadBook() async {
    try {
      if (!validateBookData()) {
        return false;
      }

      if (currentUid.isEmpty) {
        uploadStatus.value = 'User not authenticated';
        return false;
      }

      isUploading.value = true;
      uploadStatus.value = 'Uploading book...';
      uploadProgress.value = 0.3;

      // Prepare book data
      final bookData = {
        'book_name': bookName.value,
        'description': description.value,
        'price': price.value,
        'category': 'General', // Default category
        'condition': condition.value,
        'author': bookName.value,
        'language': selectedLanguage.value,
        'image_urls': imageUrls.toList(),
        'seller_id': currentUid,
        'is_sold': false,
        'currency': 'USD',
      };

      uploadProgress.value = 0.6;

      // Save to Supabase
      await _supabase.from('books').insert(bookData);

      uploadProgress.value = 0.8;

      uploadProgress.value = 1.0;
      uploadStatus.value = 'Book uploaded successfully!';
      uploadSuccess.value = true;

      // Clear cache for user's listings
      _cacheService.removeByPrefix('user_listings_$currentUid');

      // Reset form after successful upload
      await Future.delayed(const Duration(seconds: 1));
      resetForm();

      return true;
    } catch (e) {
      _logger.e('Error uploading book: $e');
      uploadStatus.value = 'Error uploading book: $e';
      uploadSuccess.value = false;
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  /// Update existing book listing
  Future<bool> updateBook(String bookId) async {
    try {
      if (!validateBookData()) {
        return false;
      }

      isUploading.value = true;
      uploadStatus.value = 'Updating book...';

      final bookData = {
        'book_name': bookName.value,
        'title': bookName.value,
        'description': description.value,
        'price': price.value,
        'category': 'General', // Default category
        'condition': condition.value,
        'language': selectedLanguage.value,
        'image_urls': imageUrls.toList(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('books').update(bookData).eq('id', bookId);

      uploadStatus.value = 'Book updated successfully!';
      uploadSuccess.value = true;

      // Clear cache
      _cacheService.removeByPrefix('user_listings_$currentUid');
      _cacheService.removeByPrefix('book_$bookId');

      return true;
    } catch (e) {
      _logger.e('Error updating book: $e');
      uploadStatus.value = 'Error updating book: $e';
      uploadSuccess.value = false;
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  /// Delete book listing
  Future<bool> deleteBook(String bookId) async {
    try {
      isUploading.value = true;
      uploadStatus.value = 'Deleting book...';

      await _supabase
          .from('books')
          .update({'is_active': false, 'is_sold': true})
          .eq('id', bookId);

      uploadStatus.value = 'Book deleted';
      uploadSuccess.value = true;

      // Clear cache
      _cacheService.removeByPrefix('user_listings_$currentUid');
      _cacheService.removeByPrefix('book_$bookId');

      return true;
    } catch (e) {
      _logger.e('Error deleting book: $e');
      uploadStatus.value = 'Error deleting book: $e';
      uploadSuccess.value = false;
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  /// Load existing book data for editing
  Future<bool> loadBook(String bookId) async {
    try {
      uploadStatus.value = 'Loading book...';

      final response = await _supabase
          .from('books')
          .select()
          .eq('id', bookId)
          .maybeSingle();

      if (response != null) {
        final data = response;

        bookName.value = data['book_name'] ?? data['title'] ?? '';
        description.value = data['description'] ?? '';
        price.value = (data['price'] as num?)?.toDouble() ?? 0.0;
        condition.value = data['condition'] ?? 'Good';
        selectedLanguage.value = data['language'] ?? 'English';

        final images = data['image_urls'] as List?;
        imageUrls.value = (images?.cast<String>().toList() ?? []);

        return true;
      }

      uploadStatus.value = 'Book not found';
      return false;
    } catch (e) {
      _logger.e('Error loading book: $e');
      uploadStatus.value = 'Error loading book: $e';
      return false;
    }
  }

  /// Add image to list
  void addImage(String imageUrl) {
    if (!imageUrls.contains(imageUrl)) {
      imageUrls.add(imageUrl);
    }
  }

  /// Remove image from list
  void removeImage(String imageUrl) {
    imageUrls.remove(imageUrl);
  }

  /// Get user's total active listings
  Future<int> getUserListingsCount() async {
    try {
      final response = await _supabase
          .from('books')
          .select()
          .eq('user_id', currentUid)
          .eq('is_active', true)
          .eq('is_sold', false);

      return (response as List).length;
    } catch (e) {
      _logger.e('Error getting listings count: $e');
      return 0;
    }
  }

  @override
  void onClose() {
    super.onClose();
  }
}
