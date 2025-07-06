import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';

class OTPVerifyScreen extends StatelessWidget {
  final String verificationId;
  final TextEditingController otp = TextEditingController();
  final AuthController authC = Get.find<AuthController>();

  OTPVerifyScreen({super.key, required this.verificationId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify OTP")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CustomInput(
              controller: otp,
              label: "OTP",
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: "Verify",
              onPressed: () => {

              },
            ),
          ],
        ),
      ),
    );
  }
}