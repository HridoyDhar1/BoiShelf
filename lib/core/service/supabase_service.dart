/// Supabase initialization and setup for the BoiShelf application
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  late SupabaseClient _client;

  SupabaseService._internal();

  factory SupabaseService() {
    return _instance;
  }

  /// Get the Supabase client instance
  SupabaseClient get client => _client;

  /// Initialize Supabase
  Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
        debug: SupabaseConfig.debugMode,
      );

      _client = Supabase.instance.client;

      if (kDebugMode) {
        print('✅ Supabase initialized successfully');
        print('URL: ${SupabaseConfig.supabaseUrl}');
        print('Environment: ${SupabaseConfig.environment}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Supabase initialization failed: $e');
      }
      rethrow;
    }
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _client.auth.currentSession != null;

  /// Get current user ID
  String? get currentUserId => _client.auth.currentUser?.id;

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Sign up new user
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signUp(email: email, password: password);
  }

  /// Sign in user
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out user
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Get session
  Session? getSession() => _client.auth.currentSession;
}

/// Global Supabase service instance
final supabaseService = SupabaseService();
