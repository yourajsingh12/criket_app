import 'package:crickle/app/services/location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/location_prediction.dart';
import '../models/match_model.dart';
import '../services/sport_service.dart';
import 'package:geolocator/geolocator.dart';

class MatchController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final selectedLatLng = Rx<LatLng?>(null);
  final SportService sportService = SportService();
  final LocationService locationService = LocationService(apiKey: 'AIzaSyDn9sKoYYRqifgExKgN7nP5Q5ntnd_bMSk');
  final RxString _lastSearchQuery = ''.obs;
  final RxString _selectedLocation = ''.obs;
  final RxList<LocationPrediction> locationSuggestions = <LocationPrediction>[].obs;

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
    if (query.length < 2) {
      locationSuggestions.clear();
      return;
    }

    if (query == _lastSearchQuery.value || query == _selectedLocation.value) return;

    _lastSearchQuery.value = query;

    try {
      _selectedLocation.value = "";

      final response = await locationService.getSuggestions(
        input: query,
        latitude: 25.5965733,
        longitude: 85.1690123,
      );

      final currentLocationOption = LocationPrediction(
        placeId: "current_location",
        text: "📍 Use Current Location",
      );

      locationSuggestions.assignAll([
        currentLocationOption,
        ...response.suggestions,
      ]);
    } catch (e) {
      locationSuggestions.clear();
      debugPrint('Location suggestion error: $e');
    }
  }


  Future<void> selectLocation(LocationPrediction result) async {
    try {
      if (result.placeId == "current_location") {
        await fetchCurrentLocation(); // Call your existing method
        return;
      }

      final details = await locationService.getPlaceDetails(result.placeId);
      selectedLatLng.value = LatLng(
        details.location.latitude,
        details.location.longitude,
      );
      locationSuggestions.clear();
      _selectedLocation.value = details.formattedAddress;
      _lastSearchQuery.value = '';
      locationController.text = details.formattedAddress;
    } catch (e) {
      Get.snackbar("Error", "Failed to get location details: $e");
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


  Future<void> fetchCurrentLocation() async {
    try {
      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always) {
          Get.snackbar("Permission Denied", "Location permission is required");
          return;
        }
      }

      // Show loading
      Get.dialog(Center(child: CircularProgressIndicator()));

      // Get position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      // Get address
      final address = await locationService.reverseGeocode(
        position.latitude,
        position.longitude,
      );

      // Update UI
      selectedLatLng.value = LatLng(position.latitude, position.longitude);
      locationController.text = address;
      _selectedLocation.value = address;
      locationSuggestions.clear();

      // Close loading
      Get.back();
    } catch (e) {
      Get.back();
      Get.snackbar("Error", "Failed to get location: ${e.toString()}");
    }
  }
}
