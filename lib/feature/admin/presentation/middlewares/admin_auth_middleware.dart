import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/services/admin_firebase_service.dart';
import '../screens/admin_dashboard_screen.dart';

class AdminAuthMiddleware extends GetMiddleware {
  final AdminSupabaseService _adminService = AdminSupabaseService();

  @override
  int? get priority => 9;

  @override
  RouteSettings? redirect(String? route) {
    return _checkAdminAccess();
  }

  RouteSettings? _checkAdminAccess() {
    User? user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      return RouteSettings(name: '/auth-screen');
    }

    // You can add additional admin check here
    // For now, just ensure user is authenticated

    return null; // Continue to the admin panel
  }
}

class AdminAuthGuard {
  static Future<bool> checkAdminAccess() async {
    try {
      User? user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        Get.snackbar(
          'Access Denied',
          'Please sign in first',
          backgroundColor: Colors.red,
        );
        return false;
      }

      AdminSupabaseService adminService = AdminSupabaseService();
      bool isAdmin = await adminService.isUserAdmin(user.id);

      if (!isAdmin) {
        Get.snackbar(
          'Access Denied',
          'You do not have admin privileges',
          backgroundColor: Colors.red,
        );
        return false;
      }

      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to verify admin access: $e',
        backgroundColor: Colors.red,
      );
      return false;
    }
  }

  static Future<void> navigateToAdminPanel() async {
    bool hasAccess = await checkAdminAccess();
    if (hasAccess) {
      Get.toNamed(AdminDashboardScreen.name);
    }
  }
}
