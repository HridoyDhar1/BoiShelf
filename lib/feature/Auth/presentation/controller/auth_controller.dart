import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/service/auth_service.dart';
import '../../../../navigation.dart';

class AuthController extends GetxController {
  static AuthController instance = Get.find();

  final SupabaseClient _supabase = Supabase.instance.client;

  RxBool isLoading = false.obs;

  Future<void> signUpUser({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (password != confirmPassword) {
      Get.snackbar(
        "ত্রুটি",
        "পাসওয়ার্ড মিলছে না!",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;
    try {
      // Create user with email and password
      final AuthResponse response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password.trim(),
      );

      if (response.user != null) {
        // Insert user data into user_profiles table
        await _supabase.from('user_profiles').insert({
          'user_id': response.user!.id,
          'name': fullName.trim(),
          'email': email.trim(),
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      // Navigate to profile creation screen or home screen
      // Get.to(() => CreateProfileScreen());
    } catch (e) {
      Get.snackbar(
        "Signup Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ User Login Function (Modify if needed)
  Future<void> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;

      // Check for admin credentials
      if (email.trim() == 'admin@boishelf.com' &&
          password.trim() == '23232323') {
        // Admin login - navigate directly to admin dashboard
        Get.offAllNamed('/admin-dashboard');
        isLoading.value = false;
        return;
      }

      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );

      if (response.user != null) {
        // Check if user is banned
        bool isBanned = await AuthService.isCurrentUserBanned();
        if (isBanned) {
          // Sign out immediately if user is banned
          await _supabase.auth.signOut();
          Get.snackbar(
            "Account Banned",
            "Your account has been banned by the administrator. Please contact support.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
            duration: const Duration(seconds: 5),
          );
          isLoading.value = false;
          return;
        }

        // Fetch user data from user_profiles table based on user ID
        // Use maybeSingle() to avoid error if profile not created yet
        await _supabase
            .from('user_profiles')
            .select()
            .eq('user_id', response.user!.id)
            .maybeSingle();

        // Save login state locally for persistent login
        await AuthService.saveLoginState();

        Get.snackbar(
          "সফল",
          "লগইন সফল হয়েছে",
          snackPosition: SnackPosition.BOTTOM,
        );

        // Navigate to the home screen
        Get.offAllNamed(CustomNavigationScreen.name);
      }
    } catch (e) {
      Get.snackbar(
        "লগইন ত্রুটি",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ✅ User Logout Function
  Future<void> logoutUser() async {
    try {
      isLoading.value = true;
      await AuthService.logout();

      Get.snackbar(
        "সফল",
        "লগআউট সফল হয়েছে",
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate to login screen
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar(
        "লগআউট ত্রুটি",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
