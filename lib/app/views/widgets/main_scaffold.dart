// lib/views/widgets/main_scaffold.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/bottom_nav_controller.dart';
import '../chat/chat_view.dart';
import '../home/home_view.dart';
import '../match/add_match_view.dart';
import '../notification/notification_view.dart';
import '../profile/profile_view.dart';

class MainScaffold extends StatelessWidget {
  final int? currentIndex;
  final Widget? child;
  final BottomNavController navController = Get.put(BottomNavController());

  MainScaffold({super.key, this.child, this.currentIndex});

  final List<Widget> screens = [
    HomeView(),
    AddMatchView(),
    ChatView(),
    NotificationView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    // Update initial index if passed
    if (currentIndex != null &&
        navController.currentIndex.value != currentIndex) {
      navController.currentIndex.value = currentIndex!;
    }

    return Obx(() => Scaffold(
      body: child ?? screens[navController.currentIndex.value],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: navController.currentIndex.value,
        onTap: navController.changeTab,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Add Match"),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Chat"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Notifications"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    ));
  }
}