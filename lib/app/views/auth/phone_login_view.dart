import 'package:crickle/app/routes/app_routes.dart';
import 'package:crickle/app/views/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/animation.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/phone_controller.dart';
import '../widgets/auth_divider.dart';
import '../widgets/social_auth_button.dart';

class PhoneLoginView extends StatelessWidget {
  PhoneLoginView({super.key});
  final controller = Get.put(PhoneLoginController());
  final authC = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: const Text('Phone Verification'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onBackground,
        actions: [
          if (authC.isOtpSent)
            TextButton(
              onPressed: authC.isLoading.value ? null : () {
                authC.resetOtpFlow();
                controller.phoneController.clear();
              },
              child: Text(
                'Change Number',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          // Background animated circles
          Positioned(
            top: -size.height * 0.2,
            right: -size.width * 0.3,
            child: AnimatedBuilder(
              animation: controller.animation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: controller.animation.value,
                  child: Container(
                    width: size.width * 0.8,
                    height: size.width * 0.8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary.withOpacity(0.1),
                          theme.colorScheme.secondary.withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: -size.height * 0.15,
            left: -size.width * 0.3,
            child: AnimatedBuilder(
              animation: controller.animation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: -controller.animation.value,
                  child: Container(
                    width: size.width * 0.7,
                    height: size.width * 0.7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.secondary.withOpacity(0.1),
                          theme.colorScheme.primary.withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Content
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: size.height * 0.05),

                // Header Text
                Text(
                  authC.isOtpSent ? 'Verify OTP' : 'Enter Phone Number',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  authC.isOtpSent
                      ? 'We sent a code to ${controller.selectedCountryCode.value}${controller.phoneController.text}'
                      : 'We\'ll send you a verification code',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onBackground.withOpacity(0.6),
                  ),
                ),
                SizedBox(height: size.height * 0.05),

                if (!authC.isOtpSent) ...[
                  _buildPhoneInputSection(),
                  SizedBox(height: size.height * 0.04),
                  Obx(() => CustomButton(
                    onPressed: ()=>{
                      if(!authC.isLoading.value){
                        controller.sendOTP()
                      }
                    },
                    text: authC.isLoading.value ? "Sending..." : "Send OTP",
                  )),
                ] else ...[
                  _buildVerifiedNumberSection(),
                  SizedBox(height: size.height * 0.04),
                  TextField(
                    controller: authC.otpController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Enter OTP',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      prefixIcon: const Icon(Icons.lock_outline),
                      counterText: '',
                    ),
                    maxLength: 6,
                    style: theme.textTheme.bodyLarge,
                  ),
                  SizedBox(height: size.height * 0.02),
                  Obx(() => CustomButton(
                    onPressed: authC.isVerifying.value ? (){} : authC.verifyOTP,
                    text: authC.isVerifying.value ? "Verifying..." : "Verify OTP",
                  )),
                  SizedBox(height: 16),
                  Center(
                    child: TextButton(
                      onPressed: authC.isLoading.value ? null : authC.resendOTP,
                      child: Text(
                        "Didn't receive code? Resend",
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
                SizedBox(height: size.height * 0.05),
                const AuthDivider(),
                SizedBox(height: size.height * 0.03),
                SocialAuthButton(
                  icon: Icons.account_circle,
                  text: "Continue with Google",
                  onTap: () => authC.signInWithGoogle(),
                ),
                const SizedBox(height: 12),
                SocialAuthButton(
                  icon: Icons.email,
                  text: "Login with Email",
                  onTap: () => Get.offAllNamed(AppRoutes.login),
                ),
              ],
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneInputSection() {
    final theme = Theme.of(Get.context!);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          children: [
            // Country code dropdown
            Obx(() => DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.selectedCountryCode.value,
                icon: const Icon(Icons.arrow_drop_down),
                elevation: 16,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                onChanged: authC.isLoading.value
                    ? null
                    : (String? newValue) {
                  if (newValue != null) {
                    controller.updateCountryCode(newValue);
                  }
                },
                items: controller.countryCodes.map((country) {
                  return DropdownMenuItem<String>(
                    value: country['code'],
                    child: Row(
                      children: [
                        Text(country['flag']!),
                        const SizedBox(width: 8),
                        Text(country['code']!),
                      ],
                    ),
                  );
                }).toList(),
              ),
            )),

            const SizedBox(width: 8),
            Container(
              width: 1,
              height: 24,
              color: theme.colorScheme.outline.withOpacity(0.3),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Phone Number",
                  hintStyle: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                ),
                enabled: !authC.isLoading.value,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerifiedNumberSection() {
    final theme = Theme.of(Get.context!);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.phone, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                'Verification code sent to',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${controller.selectedCountryCode.value}${controller.phoneController.text}',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}