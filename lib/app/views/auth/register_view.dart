import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button.dart';
import 'login_view.dart';

class RegisterView extends StatelessWidget {
  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();
  final AuthController authC = Get.find<AuthController>();

  RegisterView({super.key});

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
                          'assets/logo.png', // Replace with your logo path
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
                        text: "Register",
                        onPressed: () => authC.register(
                          email.text.trim(),
                          password.text.trim(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Center(
                        child: TextButton(
                          onPressed: () => Get.off(() => LoginView()),
                          child: const Text("Already have an account? Login"),
                        ),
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
