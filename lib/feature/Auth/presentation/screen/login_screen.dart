import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:book/core/constant/app_color.dart';

import '../../../../core/constant/app_images.dart';
import '../../../../core/widget/custom_button.dart';
import '../../../../core/widget/custom_passwordfield.dart';
import '../../../sell/presentation/widget/text_field.dart';
import '../controller/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  static const String name = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController authController = Get.put(AuthController());
  final TextEditingController emailOrPhoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();

  bool showNewPasswordField = false;
  bool isConnected = true;

  @override
  void initState() {
    super.initState();
    _checkInternetConnection();
  }

  Future<void> _checkInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    setState(() {
      isConnected = !connectivityResult.contains(ConnectivityResult.none);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        width: double.infinity,
        color: AppColors.backgroundColor,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 30),

                          /// App Logo
                          Center(
                            child: Image.asset(
                              color: AppColors.textPrimary,
                              AssetImages.appLogoOne,
                              height: 160,
                            ),
                          ),

                          const SizedBox(height: 50),

                          /// No Internet Warning
                          if (!isConnected)
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'No internet connection. Please turn on internet.',
                                style: TextStyle(color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ),

                          /// Email Field
                          CustomTextField(
                            controller: emailOrPhoneController,
                            label: "Email address",
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),

                          const SizedBox(height: 20),

                          /// Password Field
                          CustomPasswordField(
                            valid: "Enter password",
                            controller: passwordController,
                            icons: Icons.lock_outline,
                            surfixIcons: Icons.visibility,
                            hintText: "Password",
                            keyboard: TextInputType.text,
                          ),

                          const SizedBox(height: 20),

                          /// New Password (Optional)
                          if (showNewPasswordField)
                            CustomPasswordField(
                              valid: "Enter new password",
                              controller: newPasswordController,
                              icons: Icons.lock_outline,
                              hintText: "New Password",
                              keyboard: TextInputType.text,
                            ),

                          const SizedBox(height: 24),

                          /// Login Button
                          SizedBox(
                            height: 56,
                            child: CustomElevatedButton(
                              buttonName: 'Login',
                              onPressed: () {
                                if (!isConnected) {
                                  Get.snackbar(
                                    "Error",
                                    "No internet connection",
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  return;
                                }

                                if (emailOrPhoneController.text.isEmpty ||
                                    passwordController.text.isEmpty) {
                                  Get.snackbar(
                                    "Error",
                                    "Please enter email & password",
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  return;
                                }

                                authController.loginUser(
                                  email: emailOrPhoneController.text,
                                  password: passwordController.text,
                                );
                              },
                            ),
                          ),

                          const SizedBox(height: 12),

                          /// Forgot Password
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                Get.toNamed("/forgetpassword");
                              },
                              child: const Text(
                                "Forgot Password?",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          /// Sign Up Text
                          Center(
                            child: RichText(
                              text: TextSpan(
                                text: "Don’t have an account? ",
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                                children: [
                                  TextSpan(
                                    text: "Sign Up",
                                    style: const TextStyle(
                                      color: AppColors.primaryYellow,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Get.toNamed("signup");
                                      },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
