/// Supabase configuration constants for BoiShelf
class SupabaseConfig {
  // API Configuration
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'http://127.0.0.1:54321',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJvaXNoZWxmLWxvY2FsIiwicm9sZSI6ImFub24iLCJpYXQiOjE1NjAwMDAwMDAsImV4cCI6MTk2MDAwMDAwfQ.PLACEHOLDER_LOCAL_ANON_KEY',
  );

  // Database tables
  static const String userProfilesTable = 'user_profiles';
  static const String sellerProfilesTable = 'seller_profiles';
  static const String booksTable = 'books';
  static const String ordersTable = 'orders';
  static const String paymentsTable = 'payments';
  static const String reviewsTable = 'reviews';
  static const String favoritesTable = 'favorites';
  static const String searchHistoryTable = 'search_history';

  // Environment
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );
  static const bool isProduction = false; // Set to true for production
  static const bool debugMode =
      String.fromEnvironment('DEBUG', defaultValue: 'true') == 'true';
}
