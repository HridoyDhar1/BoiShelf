import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/admin_user.dart';
import '../models/admin_pdf.dart';
import '../models/ai_processing_log.dart';
import '../models/dashboard_stats.dart';
import '../models/analytics_data.dart';

/// Clean Supabase implementation for admin services
class AdminSupabaseService {
  final _supabase = Supabase.instance.client;
  final _auth = Supabase.instance.client.auth;

  /// Get all users
  Future<List<AdminUser>> getAllUsers({int limit = 50}) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      final userList = (response as List).cast<Map<String, dynamic>>();
      return userList
          .map(
            (userData) => AdminUser.fromMap(userData['id'] as String, userData),
          )
          .toList();
    } catch (e) {
      print('Error getting users: $e');
      return [];
    }
  }

  /// Search users by name or email
  Future<List<AdminUser>> searchUsers(String query, {int limit = 20}) async {
    try {
      if (query.isEmpty) return [];

      final response = await _supabase
          .from('users')
          .select()
          .or('name.ilike.%$query%,email.ilike.%$query%')
          .limit(limit);

      final userList = (response as List).cast<Map<String, dynamic>>();
      return userList
          .map(
            (userData) => AdminUser.fromMap(userData['id'] as String, userData),
          )
          .toList();
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }

  /// Ban/unban user
  Future<bool> toggleUserBanStatus(String userId, bool isBanned) async {
    try {
      await _supabase
          .from('users')
          .update({'is_banned': isBanned})
          .eq('id', userId);
      return true;
    } catch (e) {
      print('Error updating user ban status: $e');
      return false;
    }
  }

  /// Get all PDFs
  Future<List<AdminPDF>> getAllPDFs({int limit = 50}) async {
    try {
      final response = await _supabase
          .from('pdfs')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      final pdfList = (response as List).cast<Map<String, dynamic>>();
      return pdfList
          .map((pdfData) => AdminPDF.fromMap(pdfData['id'] as String, pdfData))
          .toList();
    } catch (e) {
      print('Error getting PDFs: $e');
      return [];
    }
  }

  /// Flag PDF for moderation
  Future<bool> flagPDFForModeration(String pdfId, String reason) async {
    try {
      await _supabase
          .from('pdfs')
          .update({
            'is_flagged': true,
            'moderation_reason': reason,
            'flagged_at': DateTime.now().toIso8601String(),
          })
          .eq('id', pdfId);
      return true;
    } catch (e) {
      print('Error flagging PDF: $e');
      return false;
    }
  }

  /// Get AI processing logs
  Future<List<AIProcessingLog>> getAIProcessingLogs({int limit = 50}) async {
    try {
      final response = await _supabase
          .from('ai_processing_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      final logList = (response as List).cast<Map<String, dynamic>>();
      return logList
          .map(
            (logData) =>
                AIProcessingLog.fromMap(logData['id'] as String, logData),
          )
          .toList();
    } catch (e) {
      print('Error getting AI logs: $e');
      return [];
    }
  }

  /// Get dashboard statistics
  Future<DashboardStats?> getDashboardStats() async {
    try {
      final response = await _supabase
          .from('dashboard_stats')
          .select()
          .maybeSingle();

      if (response == null) return DashboardStats.empty();
      return DashboardStats(
        totalUsers: response['total_users'] ?? 0,
        premiumUsers: response['premium_users'] ?? 0,
        pdfsUploadedToday: response['pdfs_uploaded_today'] ?? 0,
        aiRequestsToday: response['ai_requests_today'] ?? 0,
        audioGeneratedToday: response['audio_generated_today'] ?? 0,
        estimatedDailyCost: (response['estimated_daily_cost'] ?? 0).toDouble(),
        failedProcessingCount: response['failed_processing_count'] ?? 0,
        activeUsersToday: response['active_users_today'] ?? 0,
        totalMonthlyCost: (response['total_monthly_cost'] ?? 0).toDouble(),
        totalTokensUsedThisMonth: response['total_tokens_used_this_month'] ?? 0,
        totalBooks: response['total_books'] ?? 0,
      );
    } catch (e) {
      print('Error getting dashboard stats: $e');
      return DashboardStats.empty();
    }
  }

  /// Get analytics data
  Future<List<AnalyticsData>> getAnalyticsData({
    required String period,
    int limit = 100,
  }) async {
    try {
      await _supabase
          .from('analytics_data')
          .select()
          .eq('period', period)
          .order('created_at', ascending: false)
          .limit(limit);

      // For now, return empty analytics since the data structure is complex
      // TODO: Implement proper analytics data fetching when API is ready
      return [];
    } catch (e) {
      print('Error getting analytics data: $e');
      return [];
    }
  }

  /// Get current admin user ID
  String? getCurrentAdminId() {
    return _auth.currentUser?.id;
  }

  /// Check if user is admin
  Future<bool> isUserAdmin(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select('is_admin')
          .eq('id', userId)
          .maybeSingle();
      return response?['is_admin'] ?? false;
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }

  /// Get PDFs by status
  Future<List<AdminPDF>> getPDFsByStatus(
    String status, {
    int limit = 50,
  }) async {
    try {
      final response = await _supabase
          .from('pdfs')
          .select()
          .eq('status', status)
          .order('created_at', ascending: false)
          .limit(limit);

      final pdfList = (response as List).cast<Map<String, dynamic>>();
      return pdfList
          .map((pdfData) => AdminPDF.fromMap(pdfData['id'] as String, pdfData))
          .toList();
    } catch (e) {
      print('Error getting PDFs by status: $e');
      return [];
    }
  }

  /// Ban user
  Future<bool> banUser(String userId) async {
    try {
      await _supabase
          .from('users')
          .update({'is_banned': true})
          .eq('id', userId);
      return true;
    } catch (e) {
      print('Error banning user: $e');
      return false;
    }
  }

  /// Reset user usage limit
  Future<bool> resetUserUsageLimit(String userId) async {
    try {
      await _supabase
          .from('users')
          .update({'ai_requests_used': 0, 'audio_generation_used': 0})
          .eq('id', userId);
      return true;
    } catch (e) {
      print('Error resetting usage limit: $e');
      return false;
    }
  }

  /// Upgrade user to premium
  Future<bool> upgradeToPremium(String userId) async {
    try {
      await _supabase
          .from('users')
          .update({
            'is_premium': true,
            'premium_until': DateTime.now()
                .add(const Duration(days: 30))
                .toIso8601String(),
          })
          .eq('id', userId);
      return true;
    } catch (e) {
      print('Error upgrading to premium: $e');
      return false;
    }
  }

  /// Delete PDF
  Future<bool> deletePDF(String pdfId) async {
    try {
      await _supabase.from('pdfs').delete().eq('id', pdfId);
      return true;
    } catch (e) {
      print('Error deleting PDF: $e');
      return false;
    }
  }
}
