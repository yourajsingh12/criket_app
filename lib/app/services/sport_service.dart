// lib/services/sport_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class SportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<String>> getSports() async {
    final snapshot = await _firestore.collection('sports').get();
    return snapshot.docs.map((doc) => doc['title'].toString()).toList();
  }
}