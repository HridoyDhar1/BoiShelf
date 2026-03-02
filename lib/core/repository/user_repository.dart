/// User profile repository for handling user-related operations
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../service/supabase_service.dart';

class UserRepository {
  final SupabaseService _supabaseService;

  UserRepository({SupabaseService? supabaseService})
    : _supabaseService = supabaseService ?? SupabaseService();

  SupabaseClient get _client => _supabaseService.client;

  /// Create user profile
  Future<void> createUserProfile({
    required String userId,
    required String name,
    required String email,
    String? phone,
    String? gender,
    String? birth,
    String? imageUrl,
    String? location,
  }) async {
    try {
      await _client.from(SupabaseConfig.userProfilesTable).insert({
        'user_id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'gender': gender,
        'birth': birth,
        'image_url': imageUrl,
        'location': location,
      });
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  /// Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from(SupabaseConfig.userProfilesTable)
          .select()
          .eq('user_id', userId)
          .single();

      return response;
    } catch (e) {
      return null;
    }
  }

  /// Update user profile
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await _client
          .from(SupabaseConfig.userProfilesTable)
          .update(updates)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  /// Search users
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    try {
      final response = await _client
          .from(SupabaseConfig.userProfilesTable)
          .select()
          .ilike('name', '%$query%')
          .limit(10);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  /// Get seller profile
  Future<Map<String, dynamic>?> getSellerProfile(String userId) async {
    try {
      final response = await _client
          .from(SupabaseConfig.sellerProfilesTable)
          .select()
          .eq('user_id', userId)
          .single();

      return response;
    } catch (e) {
      return null;
    }
  }

  /// Create seller profile
  Future<void> createSellerProfile({
    required String userId,
    required String shopName,
    String? shopDescription,
    String? shopImageUrl,
  }) async {
    try {
      await _client.from(SupabaseConfig.sellerProfilesTable).insert({
        'user_id': userId,
        'shop_name': shopName,
        'shop_description': shopDescription,
        'shop_image_url': shopImageUrl,
      });
    } catch (e) {
      throw Exception('Failed to create seller profile: $e');
    }
  }

  /// Update seller profile
  Future<void> updateSellerProfile({
    required String userId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await _client
          .from(SupabaseConfig.sellerProfilesTable)
          .update(updates)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update seller profile: $e');
    }
  }

  /// Get seller rating
  Future<double> getSellerRating(String userId) async {
    try {
      final profile = await getSellerProfile(userId);
      return (profile?['rating'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }
}
