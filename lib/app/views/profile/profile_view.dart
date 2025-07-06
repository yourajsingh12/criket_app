import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crickle/app/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileView extends StatelessWidget {
  final User? user = FirebaseAuth.instance.currentUser;

  ProfileView({super.key});

  String getInitials(String? name) {
    if (name == null || name.isEmpty) return "U";
    return name.trim().split(" ").map((e) => e[0]).take(2).join().toUpperCase();
  }

  Widget _buildStatItem(String label, int value) {
    return Column(
      children: [
        Text("$value", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final displayName = user?.displayName ?? "User";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Picture
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.green.shade100,
                backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                child: user?.photoURL == null
                    ? Text(
                  getInitials(displayName),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                )
                    : null,
              ),
            ),
            const SizedBox(height: 12),

            // Display Name
            Text(
              displayName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 24),

            // Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem("Joined", 5),     // Replace with dynamic values
                _buildStatItem("Created", 3),
                _buildStatItem("Friends", 10),
              ],
            ),

            const SizedBox(height: 32),

            // Row: Add Sport, Add Friend
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => {
                      Get.toNamed(AppRoutes.sport)
                    },
                    icon: const Icon(Icons.sports),
                    label: const Text("Add Sport"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Get.snackbar("Add Friend", "Feature coming soon!"),
                    icon: const Icon(Icons.group_add),
                    label: const Text("Add Friend"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Help & Support
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text("Help & Support"),
              onTap: () => Get.snackbar("Support", "Contact support@example.com"),
            ),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: logout,
            ),
          ],
        ),
      ),
    );
  }
}
