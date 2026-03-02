import 'package:book/core/constant/app_color.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:book/feature/Auth/presentation/controller/auth_controller.dart';
import 'buy_history_screen.dart';
import 'my_listings_screen.dart';
import 'saved_items_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String currentUid;
  late Future<Map<String, dynamic>> userDataFuture;
  late Future<List<dynamic>> myListingsFuture;
  late Future<List<dynamic>> savedItemsFuture;

  @override
  void initState() {
    super.initState();
    currentUid = Supabase.instance.client.auth.currentUser!.id;
    userDataFuture = Supabase.instance.client
        .from('user_profiles')
        .select()
        .eq('user_id', currentUid)
        .maybeSingle()
        .then((data) => data ?? <String, dynamic>{})
        .catchError((e) => <String, dynamic>{});
    myListingsFuture = Supabase.instance.client
        .from('books')
        .select()
        .eq('seller_id', currentUid)
        .then((data) => (data as List?) ?? [])
        .catchError((e) => []);
    savedItemsFuture = Supabase.instance.client
        .from('saved_books')
        .select()
        .eq('user_id', currentUid)
        .then((data) {
          print('DEBUG: Saved items count: ${(data as List?)?.length ?? 0}');
          return (data as List?) ?? [];
        })
        .catchError((e) {
          print('ERROR loading saved items: $e');
          return [];
        });
  }

  @override
  Widget build(BuildContext context) {
    const Color accentColor = AppColors.primaryYellow;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        width: double.infinity,
        color: AppColors.backgroundColor,
        child: FutureBuilder<Map<String, dynamic>>(
          future: userDataFuture,
          builder: (context, userSnapshot) {
            if (!userSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryYellow,
                ),
              );
            }

            final userData = userSnapshot.data ?? {};
            final userName = userData['name'] ?? userData['fullName'] ?? 'User';
            final userEmail =
                userData['email'] ??
                Supabase.instance.client.auth.currentUser?.email ??
                '';
            final userLocation = userData['location'] ?? 'Not specified';
            final userImage =
                userData['image_url'] ?? 'https://via.placeholder.com/150';

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 50),
                  // --- Profile Section ---
                  Center(
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundImage: NetworkImage(userImage),
                        ),
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.lightBlueAccent,
                          child: Icon(
                            Icons.verified,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text("Verified", style: TextStyle(color: Colors.grey)),
                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Serif',
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    userEmail,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: accentColor,
                        size: 18,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        userLocation,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  // --- Stats Row ---
                  FutureBuilder<List<dynamic>>(
                    future: myListingsFuture,
                    builder: (context, listingsSnapshot) {
                      final myListingsCount = listingsSnapshot.hasData
                          ? listingsSnapshot.data?.length ?? 0
                          : 0;

                      return StreamBuilder<List<dynamic>>(
                        stream: Supabase.instance.client
                            .from('purchases')
                            .stream(primaryKey: ['id'])
                            .eq('user_id', currentUid),
                        builder: (context, purchaseSnapshot) {
                          final purchasesCount = purchaseSnapshot.hasData
                              ? (purchaseSnapshot.data?.length ?? 0)
                              : 0;

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildStatCard(
                                "LISTINGS",
                                myListingsCount.toString(),
                                accentColor,
                              ),
                              _buildStatCard(
                                "BOUGHT",
                                purchasesCount.toString(),
                                accentColor,
                              ),
                              _buildStatCard("MEMBER", "Active", accentColor),
                            ],
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 40),
                  // --- Activity Section ---
                  _buildSectionHeader("ACTIVITY"),
                  _buildListTile(
                    Icons.menu_book,
                    "My Listings",
                    accentColor,
                    onTap: () => Get.to(() => const MyListingsScreen()),
                  ),
                  _buildListTile(
                    Icons.shopping_bag,
                    "Purchase History",
                    accentColor,
                    onTap: () => Get.to(() => const BuyHistoryScreen()),
                  ),
                  FutureBuilder<List<dynamic>>(
                    future: savedItemsFuture,
                    builder: (context, snapshot) {
                      final savedCount = snapshot.hasData
                          ? (snapshot.data?.length ?? 0)
                          : 0;
                      return _buildListTile(
                        Icons.bookmark,
                        "Saved Items ($savedCount)",
                        accentColor,
                        onTap: () => Get.to(() => const SavedItemsScreen()),
                      );
                    },
                  ),

                  const SizedBox(height: 30),

                  // --- Settings Section ---
                  _buildSectionHeader("SETTINGS & PRIVACY"),
                  _buildListTile(
                    Icons.location_on_outlined,
                    "Shipping Addresses",
                    accentColor,
                  ),
                  _buildListTile(
                    Icons.settings_outlined,
                    "Settings",
                    accentColor,
                  ),
                  const SizedBox(height: 40),
                  // --- Logout Button ---
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text(
                        "Logout",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFFEBEE)),
                        backgroundColor: const Color(0xFFFFF5F5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Helper to build the 3 stat boxes
  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Helper for Section Headers
  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.black,
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Helper for List Rows
  Widget _buildListTile(
    IconData icon,
    String title,
    Color accent, {
    VoidCallback? onTap,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: accent),
          ),
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.grey,
          ),
          onTap: onTap,
        ),
        const Divider(height: 1, color: Color(0xFFF0F0F0)),
      ],
    );
  }

  // Logout confirmation dialogs
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Get.back(); // Close dialog
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                Get.back(); // Close dialog first
                try {
                  final authController = Get.find<AuthController>();
                  await authController.logoutUser();
                } catch (e) {
                  Get.snackbar(
                    "Error",
                    "Logout failed: $e",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
