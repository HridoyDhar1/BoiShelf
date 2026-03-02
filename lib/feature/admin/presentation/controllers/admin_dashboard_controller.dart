import 'package:get/get.dart';
import '../../data/models/admin_user.dart';
import '../../data/models/admin_pdf.dart';
import '../../data/models/ai_processing_log.dart';
import '../../data/models/dashboard_stats.dart';
import '../../data/models/analytics_data.dart';
import '../../data/services/admin_firebase_service.dart';

class AdminDashboardController extends GetxController {
  final AdminSupabaseService _firebaseService = AdminSupabaseService();

  final RxList<AdminUser> users = <AdminUser>[].obs;
  final RxList<AdminPDF> pdfs = <AdminPDF>[].obs;
  final RxList<AIProcessingLog> aiLogs = <AIProcessingLog>[].obs;
  final RxList<AdminUser> searchResults = <AdminUser>[].obs;
  final Rx<DashboardStats> dashboardStats = DashboardStats.empty().obs;
  final Rx<AnalyticsData> analyticsData = AnalyticsData.empty().obs;

  final RxBool isLoading = false.obs;
  final RxBool isAdmin = false.obs;
  final RxString searchQuery = ''.obs;

  @override
  void onInit() {
    super.onInit();
    checkAdminAccess();
    loadDashboardStats();
    loadUsers();
    loadPDFs();
    loadAILogs();
    loadAnalytics();
  }

  Future<void> checkAdminAccess() async {
    try {
      String? userId = _firebaseService.getCurrentAdminId();
      if (userId != null) {
        bool admin = await _firebaseService.isUserAdmin(userId);
        isAdmin.value = admin;
        if (!admin) {
          Get.back();
        }
      }
    } catch (e) {
      print('Error checking admin access: $e');
    }
  }

  Future<void> loadDashboardStats() async {
    try {
      isLoading.value = true;
      DashboardStats? stats = await _firebaseService.getDashboardStats();
      dashboardStats.value = stats ?? DashboardStats.empty();
    } catch (e) {
      print('Error loading dashboard stats: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadUsers({int limit = 50}) async {
    try {
      isLoading.value = true;
      List<AdminUser> loadedUsers = await _firebaseService.getAllUsers(
        limit: limit,
      );
      users.value = loadedUsers;
    } catch (e) {
      print('Error loading users: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> searchUsers(String query) async {
    if (query.isEmpty) {
      searchResults.clear();
      return;
    }
    try {
      isLoading.value = true;
      searchQuery.value = query;
      List<AdminUser> results = await _firebaseService.searchUsers(query);
      searchResults.value = results;
    } catch (e) {
      print('Error searching users: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadPDFs({int limit = 50}) async {
    try {
      isLoading.value = true;
      List<AdminPDF> loadedPDFs = await _firebaseService.getAllPDFs(
        limit: limit,
      );
      pdfs.value = loadedPDFs;
    } catch (e) {
      print('Error loading PDFs: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getPDFsByStatus(ProcessingStatus status) async {
    try {
      isLoading.value = true;
      List<AdminPDF> loadedPDFs = await _firebaseService.getPDFsByStatus(
        status.toString().split('.').last,
      );
      pdfs.value = loadedPDFs;
    } catch (e) {
      print('Error loading PDFs by status: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> banUser(String userId) async {
    try {
      bool result = await _firebaseService.banUser(userId);
      if (result) {
        loadUsers();
        Get.snackbar('Success', 'User banned successfully');
      }
      return result;
    } catch (e) {
      print('Error banning user: $e');
      return false;
    }
  }

  Future<bool> resetUserUsageLimit(String userId) async {
    try {
      bool result = await _firebaseService.resetUserUsageLimit(userId);
      if (result) {
        loadUsers();
        Get.snackbar('Success', 'Usage limit reset successfully');
      }
      return result;
    } catch (e) {
      print('Error resetting usage limit: $e');
      return false;
    }
  }

  Future<bool> upgradeToPremium(String userId) async {
    try {
      bool result = await _firebaseService.upgradeToPremium(userId);
      if (result) {
        loadUsers();
        Get.snackbar('Success', 'User upgraded to premium');
      }
      return result;
    } catch (e) {
      print('Error upgrading user: $e');
      return false;
    }
  }

  Future<bool> deletePDF(String pdfId) async {
    try {
      bool result = await _firebaseService.deletePDF(pdfId);
      if (result) {
        loadPDFs();
        Get.snackbar('Success', 'PDF deleted successfully');
      }
      return result;
    } catch (e) {
      print('Error deleting PDF: $e');
      return false;
    }
  }

  Future<bool> flagPDF(String pdfId, String reason) async {
    try {
      bool result = await _firebaseService.flagPDFForModeration(pdfId, reason);
      if (result) {
        loadPDFs();
        Get.snackbar('Success', 'PDF flagged for moderation');
      }
      return result;
    } catch (e) {
      print('Error flagging PDF: $e');
      return false;
    }
  }

  Future<void> loadAILogs({int limit = 50}) async {
    try {
      isLoading.value = true;
      List<AIProcessingLog> logs = await _firebaseService.getAIProcessingLogs(
        limit: limit,
      );
      aiLogs.value = logs;
    } catch (e) {
      print('Error loading AI logs: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadAnalytics() async {
    try {
      List<AnalyticsData> data = await _firebaseService.getAnalyticsData(
        period: 'monthly',
      );
      analyticsData.value = data.isNotEmpty
          ? data.first
          : AnalyticsData.empty();
    } catch (e) {
      print('Error loading analytics: $e');
    }
  }
}
