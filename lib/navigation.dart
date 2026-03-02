import 'dart:async';
import 'package:book/core/config/navigation_controller.dart';
import 'package:book/core/constant/app_color.dart';
import 'package:book/core/service/auth_service.dart';

import 'package:book/feature/Chat/presentation/screen/chat_list.dart';

import 'package:book/feature/explore/presentation/screen/explore_screen.dart';
import 'package:book/feature/home/presentation/screen/home_screen.dart';
import 'package:book/feature/profile/presentation/screen/profile_screen.dart';
import 'package:book/feature/sell/presentation/screen/sell_book.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomNavigationScreen extends StatefulWidget {
  static const String name = '/navigation';

  @override
  State<CustomNavigationScreen> createState() => _CustomNavigationScreenState();
}

class _CustomNavigationScreenState extends State<CustomNavigationScreen> {
  final NavigationController navigationController = Get.put(
    NavigationController(),
  );
  late StreamSubscription<bool> _banStatusSubscription;

  @override
  void initState() {
    super.initState();
    _monitorBanStatus();
  }

  void _monitorBanStatus() {
    _banStatusSubscription = AuthService.getBanStatusStream().listen((
      isBanned,
    ) {
      if (isBanned) {
        _showBanDialog();
      }
    });
  }

  void _showBanDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Account Banned'),
        content: const Text(
          'Your account has been banned by the administrator. You will now be logged out.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService.logout();
              Get.offAllNamed('/login');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _banStatusSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        return IndexedStack(
          index: navigationController.selectedIndex.value,
          children: [
            HomeScreen(),
            ExploreScreen(),
            SellBookScreen(),

            ChatListScreen(),
            ProfileScreen(),
          ],
        );
      }),
      bottomNavigationBar: Obx(() {
        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AppColors.cardBackground,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            backgroundColor: AppColors.cardBackground,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Color(0xffec6d13),
            unselectedItemColor: AppColors.textLight,
            currentIndex: navigationController.selectedIndex.value,
            onTap: (index) => navigationController.updateIndex(index),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'HOME',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.explore),
                label: 'EXPLORE',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.add),
                label: 'Add',
              ),
              // Chat item with badge
              BottomNavigationBarItem(
                icon: Stack(
                  children: [
                    const Icon(Icons.chat_bubble_outline),
                    if (navigationController.unreadMessageCount.value > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primaryYellow,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            navigationController.unreadMessageCount.value > 99
                                ? '99+'
                                : '${navigationController.unreadMessageCount.value}',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                label: 'Chat',
              ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'PROFILE',
              ),
            ],
          ),
        );
      }),
    );
  }
}
