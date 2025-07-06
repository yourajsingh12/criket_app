import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  final selectedCategory = ''.obs;
  final sports = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    fetchSports();
    super.onInit();
  }

  void fetchSports() async {
    final snapshot = await FirebaseFirestore.instance.collection('sports').get();
    sports.assignAll(snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'name': data['title'] ?? '',
        'iconUrl': data['iconUrl'] ?? '',
      };
    }).toList());
  }

  void toggleCategory(String name) {
    if (selectedCategory.value == name) {
      selectedCategory.value = '';
    } else {
      selectedCategory.value = name;
    }
  }
}
