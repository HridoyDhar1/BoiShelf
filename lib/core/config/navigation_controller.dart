import 'package:get/get.dart';

class NavigationController extends GetxController {
  var selectedIndex = 0.obs;
  var unreadMessageCount = 0.obs;

  void updateIndex(int index) {
    selectedIndex.value = index;
  }

  void updateUnreadCount(int count) {
    unreadMessageCount.value = count;
  }

  void incrementUnread() {
    unreadMessageCount.value++;
  }

  void decrementUnread() {
    if (unreadMessageCount.value > 0) {
      unreadMessageCount.value--;
    }
  }

  void resetUnread() {
    unreadMessageCount.value = 0;
  }
}
