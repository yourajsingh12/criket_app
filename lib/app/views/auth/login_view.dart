import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import '../widgets/social_auth_button.dart';
import '../widgets/auth_divider.dart';
import 'phone_login_view.dart';
import 'register_view.dart';

class LoginView extends StatelessWidget {
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  final AuthController authC = Get.find<AuthController>();

  LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 48,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Logo
                      Center(
                        child: Image.asset(
                          'assets/logo.png',
                          height: 100,
                        ),
                      ),

                      const SizedBox(height: 48),

                      const Text("Email", style: TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      CustomInput(
                        controller: email,
                        label: "",
                        keyboardType: TextInputType.emailAddress,
                      ),

                      const SizedBox(height: 16),

                      const Text("Password", style: TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      CustomInput(
                        controller: password,
                        label: "",
                        isPassword: true,
                      ),

                      const SizedBox(height: 24),

                      CustomButton(
                        text: "Login",
                        onPressed: () => authC.login(
                          email.text.trim(),
                          password.text.trim(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Center(
                        child: TextButton(
                          onPressed: () => Get.to(() => RegisterView()),
                          child: const Text("Don't have an account? Sign up"),
                        ),
                      ),

                      const SizedBox(height: 24),
                      const AuthDivider(),

                      const SizedBox(height: 16),

                      SocialAuthButton(
                        icon: Icons.account_circle,
                        text: "Continue with Google",
                        onTap: () => authC.signInWithGoogle(),
                      ),

                      const SizedBox(height: 12),

                      SocialAuthButton(
                        icon: Icons.phone,
                        text: "Continue with Phone",
                        onTap: () => Get.to(() => PhoneLoginView()),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}