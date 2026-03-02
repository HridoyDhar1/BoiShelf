import 'package:supabase_flutter/supabase_flutter.dart';

/// Storage bucket initialization service
/// Ensures all required storage buckets exist in Supabase
class StorageInitializationService {
  static final _supabase = Supabase.instance.client;

  /// Initialize all storage buckets
  static Future<void> initializeStorageBuckets() async {
    // Try to initialize, but don't block app startup on failure
    try {
      await Future.wait([
        _ensureBucketExists('books'),
        _ensureBucketExists('profiles'),
        _ensureBucketExists('audiobooks'),
        _ensureBucketExists('notes'),
      ], eagerError: false);
      print('✅ Storage bucket initialization completed');
    } catch (e) {
      print('⚠️ Storage initialization encountered issues: $e');
      // Non-fatal - app will continue and buckets might already exist
    }
  }

  /// Ensure a specific bucket exists, create if missing
  static Future<void> _ensureBucketExists(String bucketName) async {
    try {
      // Try to list bucket contents - this will fail if bucket doesn't exist
      await _supabase.storage.from(bucketName).list();
      print('✅ Storage bucket exists: $bucketName');
    } catch (e) {
      try {
        // Bucket doesn't exist, try to create it
        await _supabase.storage.createBucket(
          bucketName,
          const BucketOptions(public: true),
        );
        print('✅ Created storage bucket: $bucketName');
      } catch (createError) {
        // Creation failed - bucket might already exist or user lacks permissions
        print('⚠️ Could not create bucket $bucketName: $createError');
        // Continue anyway - bucket might exist but be inaccessible to check
      }
    }
  }
}
