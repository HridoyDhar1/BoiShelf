import 'package:book/features/auth/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> signup(String email, String password, String name);
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient supabaseClient;

  AuthRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      final response = await supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('User is null after login');
      }

      final userProfile = await supabaseClient
          .from('user_profiles')
          .select()
          .eq('user_id', user.id)
          .single();

      return UserModel(
        id: user.id,
        email: user.email ?? '',
        name: userProfile['name'] ?? 'Unknown',
        imageUrl: userProfile['image_url'],
        phoneNumber: userProfile['phone_number'],
        location: userProfile['location'],
      );
    } on AuthException catch (e) {
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<UserModel> signup(String email, String password, String name) async {
    try {
      final response = await supabaseClient.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        throw Exception('User is null after signup');
      }

      // Create user profile
      await supabaseClient.from('user_profiles').insert({
        'user_id': user.id,
        'email': email,
        'name': name,
      });

      return UserModel(id: user.id, email: email, name: name);
    } on AuthException catch (e) {
      throw Exception('Signup failed: ${e.message}');
    } catch (e) {
      throw Exception('Signup failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await supabaseClient.auth.signOut();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = supabaseClient.auth.currentUser;
      if (user == null) return null;

      final userProfile = await supabaseClient
          .from('user_profiles')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (userProfile == null) return null;

      return UserModel(
        id: user.id,
        email: user.email ?? '',
        name: userProfile['name'] ?? 'Unknown',
        imageUrl: userProfile['image_url'],
        phoneNumber: userProfile['phone_number'],
        location: userProfile['location'],
      );
    } catch (e) {
      return null;
    }
  }
}
