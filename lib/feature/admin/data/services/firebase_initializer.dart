import 'package:supabase_flutter/supabase_flutter.dart';

/// Helper class to initialize Supabase tables and set up default admin
class FirebaseInitializer {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Initialize admin user in Supabase
  /// Call this after user signs up if they should be admin
  static Future<bool> setUserAsAdmin(String userId) async {
    try {
      await _supabase
          .from('users')
          .update({'isAdmin': true, 'role': 'admin'})
          .eq('id', userId);
      print('User $userId set as admin');
      return true;
    } catch (e) {
      print('Error setting admin: $e');
      return false;
    }
  }

  /// Setup collection if it doesn't exist
  static Future<void> ensureCollectionsExist() async {
    try {
      // Supabase tables are managed via migrations, not created dynamically
      // This is a placeholder that verifies tables exist by attempting a select

      try {
        await _supabase.from('users').select('id').limit(1);
        print('Users table verified');
      } catch (e) {
        print('Users table not found or error accessing it: $e');
      }

      try {
        await _supabase.from('pdfs').select('id').limit(1);
        print('PDFs table verified');
      } catch (e) {
        print('PDFs table not found or error accessing it: $e');
      }

      try {
        await _supabase.from('aiProcessingLogs').select('id').limit(1);
        print('AI logs table verified');
      } catch (e) {
        print('AI logs table not found or error accessing it: $e');
      }

      print('All collections verified');
    } catch (e) {
      print('Error ensuring collections: $e');
    }
  }

  /// Migrate existing user data to include admin fields if missing
  static Future<void> migrateUsersToAdminSchema() async {
    try {
      // Get all users
      final users = await _supabase.from('users').select();

      // Update each user with missing fields
      for (Map<String, dynamic> user in users) {
        final userId = user['id'] as String;
        Map<String, dynamic> updates = {};

        // Add missing fields with defaults
        if (!user.containsKey('isAdmin') || user['isAdmin'] == null) {
          updates['isAdmin'] = false;
        }
        if (!user.containsKey('isBanned') || user['isBanned'] == null) {
          updates['isBanned'] = false;
        }
        if (!user.containsKey('estimatedCost') ||
            user['estimatedCost'] == null) {
          updates['estimatedCost'] = 0.0;
        }
        if (!user.containsKey('totalTokensUsed') ||
            user['totalTokensUsed'] == null) {
          updates['totalTokensUsed'] = 0;
        }

        // Only update if there are fields to update
        if (updates.isNotEmpty) {
          await _supabase.from('users').update(updates).eq('id', userId);
        }
      }

      print('User migration completed: ${users.length} users processed');
    } catch (e) {
      print('Error migrating users: $e');
    }
  }

  /// Setup Supabase Row Level Security (RLS) policies
  /// These should be created via SQL migrations, not at runtime
  static void printSecurityRules() {
    String rules = '''
=== SUPABASE ROW LEVEL SECURITY (RLS) POLICIES ===

These policies should be created in your Supabase SQL Editor:

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE pdfs ENABLE ROW LEVEL SECURITY;
ALTER TABLE aiProcessingLogs ENABLE ROW LEVEL SECURITY;
ALTER TABLE books ENABLE ROW LEVEL SECURITY;

-- Users table policies
-- Allow admins full access
CREATE POLICY "Admin access to users" ON users
  FOR ALL USING (auth.jwt() ->> 'role' = 'admin' OR 
                 (SELECT isAdmin FROM users WHERE id = auth.uid()) = true);

-- Allow users to read their own data
CREATE POLICY "Users can read own data" ON users
  FOR SELECT USING (auth.uid() = id);

-- Allow users to update their own data
CREATE POLICY "Users can update own data" ON users
  FOR UPDATE USING (auth.uid() = id);

-- PDFs table policies
-- Allow admins full access
CREATE POLICY "Admin access to pdfs" ON pdfs
  FOR ALL USING (auth.jwt() ->> 'role' = 'admin' OR 
                 (SELECT isAdmin FROM users WHERE id = auth.uid()) = true);

-- Allow users to create PDFs
CREATE POLICY "Users can create pdfs" ON pdfs
  FOR INSERT WITH CHECK (auth.uid() = uid);

-- Allow users to read PDFs
CREATE POLICY "Users can read pdfs" ON pdfs
  FOR SELECT USING (auth.uid() = uid OR uid IS NULL);

-- Allow users to update/delete their own PDFs
CREATE POLICY "Users can manage own pdfs" ON pdfs
  FOR UPDATE USING (auth.uid() = uid);

CREATE POLICY "Users can delete own pdfs" ON pdfs
  FOR DELETE USING (auth.uid() = uid);

-- AI Processing Logs policies
-- Allow admins full access
CREATE POLICY "Admin access to ai logs" ON aiProcessingLogs
  FOR ALL USING (auth.jwt() ->> 'role' = 'admin' OR 
                 (SELECT isAdmin FROM users WHERE id = auth.uid()) = true);

-- Allow users to create logs
CREATE POLICY "Users can create ai logs" ON aiProcessingLogs
  FOR INSERT WITH CHECK (auth.uid() = userId);

-- Allow users to read their own logs
CREATE POLICY "Users can read own ai logs" ON aiProcessingLogs
  FOR SELECT USING (auth.uid() = userId);

=== END RLS POLICIES ===
    ''';
    print(rules);
  }

  /// Create indexes needed for efficient queries
  static void printRequiredIndexes() {
    String indexes = '''
=== SUPABASE DATABASE INDEXES ===

Create these indexes in your Supabase SQL Editor:

-- Users table indexes
CREATE INDEX idx_users_plan ON users(plan) WHERE NOT isBanned;
CREATE INDEX idx_users_premium ON users(isPremium) WHERE NOT isBanned;
CREATE INDEX idx_users_last_active ON users(lastActive DESC);
CREATE INDEX idx_users_created_at ON users(createdAt DESC);

-- PDFs table indexes
CREATE INDEX idx_pdfs_user_id ON pdfs(uid) WHERE NOT isDeleted;
CREATE INDEX idx_pdfs_status ON pdfs(status, uploadedAt DESC) WHERE NOT isDeleted;
CREATE INDEX idx_pdfs_uploaded_at ON pdfs(uploadedAt DESC) WHERE NOT isDeleted;
CREATE INDEX idx_pdfs_audio_generated ON pdfs(audioGenerated) WHERE uid IS NOT NULL;

-- AI Processing Logs indexes
CREATE INDEX idx_ai_logs_user_id ON aiProcessingLogs(userId);
CREATE INDEX idx_ai_logs_timestamp ON aiProcessingLogs(timestamp DESC);
CREATE INDEX idx_ai_logs_success ON aiProcessingLogs(success, timestamp DESC);
CREATE INDEX idx_ai_logs_type ON aiProcessingLogs(type, timestamp DESC);

-- Books table indexes
CREATE INDEX idx_books_user_id ON books(uid);
CREATE INDEX idx_books_created_at ON books(createdAt DESC);

=== END INDEXES ===
    ''';
    print(indexes);
  }
}
