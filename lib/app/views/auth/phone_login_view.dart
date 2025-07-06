import 'package:crickle/app/routes/app_routes.dart';
import 'package:crickle/app/views/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/phone_controller.dart';
import '../widgets/social_auth_button.dart';

class PhoneLoginView extends StatelessWidget {
  PhoneLoginView({super.key});
  final controller = Get.put(PhoneLoginController());
  final authC = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Login'),
        actions: [
          if (authC.isOtpSent)
            TextButton(
              onPressed: () {
                authC.resetOtpFlow();
                controller.phoneController.clear();
              },
              child: const Text('Change Number', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!authC.isOtpSent) ...[
              _buildPhoneInputSection(),
              const SizedBox(height: 20),
              CustomButton(
                onPressed: controller.sendOTP,
                text: "Send Otp",
              ),
            ] else ...[
              _buildVerifiedNumberSection(),
              const SizedBox(height: 20),
              TextField(
                controller: authC.otpController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Enter OTP',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                maxLength: 6,
              ),
              const SizedBox(height: 20),
              CustomButton(
                onPressed: authC.verifyOTP,
                text: "Verify Otp",
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: authC.resendOTP,
                child: const Text("Didn't receive code? Resend"),
              ),
            ],
            const SizedBox(height: 30),
            const Center(child: Text('OR')),
            const SizedBox(height: 20),
            SocialAuthButton(
              icon: Icons.account_circle,
              text: "Continue with Google",
              onTap: () => authC.signInWithGoogle(),
            ),

            const SizedBox(height: 12),

            SocialAuthButton(
              icon: Icons.email,
              text: "Login with Email",
              onTap: () => {
                Get.offAllNamed(AppRoutes.login)
              },
            ),
            // Your alternative login options here
          ],
        )),
      ),
    );
  }

  Widget _buildPhoneInputSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Enter your phone number', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              // Country code dropdown
              DropdownButton<String>(
                value: controller.selectedCountryCode.value,
                items: controller.countryCodes.map((country) {
                  return DropdownMenuItem<String>(
                    value: country['code'],
                    child: Text('${country['flag']} ${country['code']}'),
                  );
                }).toList(),
                onChanged: (value) => controller.updateCountryCode(value!),
              ),
              Expanded(
                child: TextField(
                  controller: controller.phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: 'Phone Number',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerifiedNumberSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Verify your phone number', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: '${controller.selectedCountryCode.value}${controller.phoneController.text}',
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.phone),
            border: OutlineInputBorder(),
          ),
          enabled: false,
          style: TextStyle(color: Colors.grey[700]),
        ),
        const SizedBox(height: 10),
        Text(
          'We sent a verification code to your number',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ],
    );
  }
}