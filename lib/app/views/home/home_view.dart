import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/home_controller.dart';
import '../../routes/app_routes.dart';
import '../widgets/main_scaffold.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key});
  final controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search & Profile
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search...",
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.person, color: Colors.black),
                  onPressed: () => Get.offAll(() => MainScaffold(currentIndex: 4)),
                )
              ],
            ),

            const SizedBox(height: 24),

            // Categories
            Obx(() {
              if (controller.sports.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: controller.sports.map((cat) {
                    final isSelected = controller.selectedCategory.value == cat['name'];
                    return GestureDetector(
                      onTap: () => controller.toggleCategory(cat['name']),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          children: [
                            CircleAvatar(
                              backgroundColor: isSelected ? Colors.green : Colors.green.shade100,
                              radius: 28,
                              backgroundImage: NetworkImage(cat['iconUrl']),
                              child: cat['iconUrl'].isEmpty
                                  ? const Icon(Icons.sports, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(height: 4),
                            Text(cat['name'], style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            }),

            const SizedBox(height: 24),
            const Text("Nearby Matches", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // Matches List
            Expanded(
              child: Obx(() {
                final query = FirebaseFirestore.instance
                    .collection('matches')
                    .orderBy('createdAt', descending: true);

                final filteredQuery = controller.selectedCategory.value.isEmpty
                    ? query
                    : query.where('sport', isEqualTo: controller.selectedCategory.value);

                return StreamBuilder<QuerySnapshot>(
                  stream: filteredQuery.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No matches found."));
                    }

                    final matches = snapshot.data!.docs;

                    return ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, index) {
                        final match = matches[index].data() as Map<String, dynamic>;
                        final dateTime = (match['dateTime'] as Timestamp).toDate();
                        final date = DateFormat('dd MMM yyyy').format(dateTime);
                        final time = DateFormat('hh:mm a').format(dateTime);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: Image.asset(
                              getSportIcon(match['sport'] ?? ''),
                              width: 40,
                              errorBuilder: (_, __, ___) => const Icon(Icons.sports),
                            ),
                            title: Text(match['sport'] ?? ''),
                            subtitle: Text("$date • $time\n${match['location']}"),
                            isThreeLine: true,
                            trailing: ElevatedButton(
                              onPressed: () {
                                // TODO: Handle join logic
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text("Join"),
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  String getSportIcon(String sport) {
    switch (sport.toLowerCase()) {
      case 'cricket':
        return 'assets/cricket_icon.png';
      case 'gym':
        return 'assets/gym_icon.png';
      case 'badminton':
        return 'assets/badminton_icon.png';
      case 'pickleball':
        return 'assets/pickleball_icon.png';
      default:
        return 'assets/default_sport.png';
    }
  }
}
