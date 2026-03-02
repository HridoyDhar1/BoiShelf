import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _loginStatusKey = 'is_logged_in';
  static const String _userIdKey = 'user_id';
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Check if user is currently logged in (Supabase)
  static bool isUserLoggedIn() {
    return _supabase.auth.currentUser != null;
  }

  /// Get current user
  static User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }

  /// Save login state to local storage
  static Future<void> saveLoginState() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_loginStatusKey, true);
        await prefs.setString(_userIdKey, user.id);
        print('DEBUG: Login state saved for user: ${user.id}');
      }
    } catch (e) {
      print('Error saving login state: $e');
    }
  }

  /// Check if login was saved locally
  static Future<bool> isLoginSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_loginStatusKey) ?? false;
    } catch (e) {
      print('Error checking login state: $e');
      return false;
    }
  }

  /// Get saved user ID
  static Future<String?> getSavedUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_userIdKey);
    } catch (e) {
      print('Error getting saved user ID: $e');
      return null;
    }
  }

  /// Check if current user is banned
  static Future<bool> isCurrentUserBanned() async {
    try {
      User? user = _supabase.auth.currentUser;
      if (user == null) return false;

      final response = await _supabase
          .from('user_profiles')
          .select('is_banned')
          .eq('user_id', user.id)
          .single();

      return response['is_banned'] ?? false;
    } catch (e) {
      print('Error checking ban status: $e');
      return false;
    }
  }

  /// Get real-time ban status stream
  static Stream<bool> getBanStatusStream() {
    User? user = _supabase.auth.currentUser;
    if (user == null) {
      return Stream.value(false);
    }

    return _supabase
        .from('user_profiles')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .map((List<dynamic> data) {
          try {
            if (data.isNotEmpty) {
              final doc = data[0] as Map<String, dynamic>;
              return doc['is_banned'] ?? false;
            }
            return false;
          } catch (e) {
            print('Error reading ban status: $e');
            return false;
          }
        });
  }

  /// Logout and clear saved login state
  static Future<void> logout() async {
    try {
      // Sign out from Supabase
      await _supabase.auth.signOut();

      // Clear local login state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_loginStatusKey, false);
      await prefs.remove(_userIdKey);
      print('DEBUG: User logged out and login state cleared');
    } catch (e) {
      print('Error during logout: $e');
    }
  }
}
