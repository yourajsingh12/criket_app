// lib/controllers/sport_controller.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/sport_model.dart';
import 'package:image_picker/image_picker.dart';

class SportController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  final titleController = TextEditingController();
  Rx<File?> selectedImage = Rx<File?>(null);
  RxBool isLoading = false.obs;

  Future<void> pickImage() async {
    final status = await Permission.photos.request();

    if (status.isGranted) {
      try {
        final picker = ImagePicker();
        final picked = await picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 70,
        );

        if (picked != null) {
          selectedImage.value = File(picked.path);
        } else {
          Get.snackbar("Cancelled", "No image selected.");
        }
      } catch (e) {
        Get.snackbar("Error", "Failed to pick image: $e");
      }
    } else {
      Get.snackbar("Permission Denied", "Photo access permission is required.");
    }
  }

  Future<void> createSport() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar("Error", "User not logged in");
        return;
      }

      if (titleController.text.trim().isEmpty || selectedImage.value == null) {
        Get.snackbar("Error", "Please provide title and icon");
        return;
      }

      isLoading.value = true;

      // Upload icon to Firebase Storage
      final file = selectedImage.value!;
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final ref = _storage.ref().child("sports/$fileName.png");
      final uploadTask = await ref.putFile(file);
      final iconUrl = await uploadTask.ref.getDownloadURL();

      // Create SportModel
      final docRef = _firestore.collection('sports').doc();
      final sport = SportModel(
        id: docRef.id,
        title: titleController.text.trim(),
        iconUrl: iconUrl,
        createdBy: user.uid,
        createdAt: DateTime.now(),
      );

      await docRef.set(sport.toMap());
      isLoading.value = false;

      Get.back();
      Get.snackbar("Success", "Sport added successfully");
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", e.toString());
    }
  }
}