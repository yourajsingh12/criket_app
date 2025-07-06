import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_webservice/places.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/match_model.dart';
import '../services/sport_service.dart';

class MatchController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final selectedLatLng = Rx<LatLng?>(null);
  final SportService sportService = SportService();

  final GoogleMapsPlaces _places = GoogleMapsPlaces(apiKey: 'AIzaSyDn9sKoYYRqifgExKgN7nP5Q5ntnd_bMSk');
  final RxList<PlacesSearchResult> locationSuggestions = <PlacesSearchResult>[].obs;

  // Inputs
  final selectedSport = "Cricket".obs;
  final dateController = TextEditingController();
  final timeController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();
  final accessType = "public".obs;
  final selectedFormat = "Men's".obs;

  final sports = <String>[].obs;
  List<String> formats = ["Men's", "Women's", "Mixed"];

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  @override
  void onInit() {
    super.onInit();
    loadSports();
  }

  Future<void> loadSports() async {
    try {
      final titles = await sportService.getSports();
      sports.assignAll(titles);
      if (sports.isNotEmpty && !sports.contains(selectedSport.value)) {
        selectedSport.value = sports.first;
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to load sports: $e");
    }
  }

  Future<void> getLocationSuggestions(String query) async {
    if (query.isEmpty) {
      locationSuggestions.clear();
      return;
    }

    try {
      final response = await _places.searchByText(
        query,
        language: 'en',
      );

      if (response.isOkay) {
        locationSuggestions.assignAll(response.results);
      } else {
        locationSuggestions.clear();
      }
    } catch (e) {
      locationSuggestions.clear();
      debugPrint('Location suggestion error: $e');
    }
  }

  Future<void> selectLocation(PlacesSearchResult result) async {
    try {
      final details = await _places.getDetailsByPlaceId(result.placeId);
      if (details.status == "OK") {
        final location = details.result.geometry!.location;
        selectedLatLng.value = LatLng(location.lat, location.lng);
        locationController.text = result.name;
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to get location details");
    }
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      selectedDate = picked;
      dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      selectedTime = picked;
      final now = DateTime.now();
      final dt = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
      timeController.text = DateFormat('hh:mm a').format(dt);
    }
  }

  Future<void> createMatch() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar("Error", "User not logged in");
        return;
      }

      if (selectedDate == null || selectedTime == null ||
          locationController.text.isEmpty ||
          descriptionController.text.isEmpty) {
        Get.snackbar("Error", "Please fill all fields");
        return;
      }

      final DateTime matchDateTime = DateTime(
        selectedDate!.year,
        selectedDate!.month,
        selectedDate!.day,
        selectedTime!.hour,
        selectedTime!.minute,
      );

      final match = MatchModel(
        id: '',
        sport: selectedSport.value,
        dateTime: matchDateTime,
        location: locationController.text,
        description: descriptionController.text,
        access: accessType.value,
        format: selectedFormat.value,
        createdBy: user.uid,
        createdAt: Timestamp.now(),
        lat: selectedLatLng.value?.latitude ?? 0.0,
        lng: selectedLatLng.value?.longitude ?? 0.0,
      );

      await _firestore.collection('matches').add(match.toMap());

      Get.back();
      Get.snackbar("Success", "Match created successfully");
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }
}
