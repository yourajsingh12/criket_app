import 'package:crickle/app/controllers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PhoneLoginController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final phoneController = TextEditingController();
  final authC = Get.find<AuthController>();
  late AnimationController animationController;
  late Animation<double> animation;

  // Country code variables
  var selectedCountryCode = '+1'.obs;
  final countryCodes = [
    {'code': '+1', 'name': 'United States', 'flag': '🇺🇸'},
    {'code': '+91', 'name': 'India', 'flag': '🇮🇳'},
  ].obs;

  @override
  void onInit() {
    animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    animation = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );
    super.onInit();
  }

  String getFullPhoneNumber() {
    return '${selectedCountryCode.value}${phoneController.text.trim()}';
  }

  @override
  void onClose() {
    animationController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  void updateCountryCode(String code) {
    selectedCountryCode.value = code;
  }

  void sendOTP() {
    if (phoneController.text.trim().isEmpty) {
      Get.snackbar("Error", "Please enter your phone number");
    } else {
      final fullPhoneNumber = '${selectedCountryCode.value}${phoneController.text.trim()}';
      authC.signInWithPhone(fullPhoneNumber);
    }
  }
}