/// Supabase configuration constants
class SupabaseConfig {
  // Supabase URL and API key
  static const String supabaseUrl = 'https://jdknqxmjpcmdokcfyjoj.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Impka25xeG1qcGNtZG9rY2Z5am9qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MDMwNzQ3NTgsImV4cCI6MjAxODY1MDc1OH0.sKs8F5YHDxSLlLsDY95qhBkJhvkAXQWqAlVXpNceLu8';

  // Environment
  static const String environment = 'production';
  static const bool debugMode = false;

  // Database tables
  static const String usersTable = 'user_profiles';
  static const String booksTable = 'books';
  static const String categoriesTable = 'categories';
  static const String savedBooksTable = 'saved_books';
  static const String chatsTable = 'chats';
  static const String conversationsTable = 'conversations';
  static const String reviewsTable = 'reviews';
  static const String transactionsTable = 'transactions';

  // Storage buckets
  static const String bookImagesStorageBucket = 'book-images';
  static const String profileImagesStorageBucket = 'profile-images';
  static const String pdfStorageBucket = 'pdf-files';
  static const String audioStorageBucket = 'audio-files';
}
