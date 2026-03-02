import 'package:book/feature/sell/presentation/widget/text_field.dart';
import 'package:book/core/constant/app_color.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widget/custom_button.dart';
import '../../../../core/widget/custom_passwordfield.dart';
import '../../../../core/service/auth_service.dart';
import '../../../../core/widget/location_picker_screen.dart';

import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  static const String name = '/signup';

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController locationController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isSigningUp = false; // Prevent duplicate signup attempts

  Future<void> signUpUser() async {
    // Prevent duplicate signup attempts
    if (_isSigningUp) return;

    setState(() => _isSigningUp = true);
    setState(() => _isLoading = true);

    try {
      final AuthResponse response = await _supabase.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (response.user != null) {
        await _supabase.from("user_profiles").insert({
          "user_id": response.user!.id,
          "name": fullNameController.text.trim(),
          "email": emailController.text.trim(),
          "location": locationController.text.trim(),
          "created_at": DateTime.now().toIso8601String(),
        });

        // Save login state
        await AuthService.saveLoginState();

        Get.offNamed('/create_profile');
      }
    } catch (e) {
      // Use ScaffoldMessenger instead of Get.snackbar to avoid overlay issues
      if (mounted) {
        String errorMessage = e.toString();

        // Handle specific Supabase errors
        if (e.toString().contains('over_email_send_limit') ||
            e.toString().contains('over_email_send_rate_limit')) {
          errorMessage =
              'Too many signup attempts. Please wait 60 seconds and try again, or disable email verification in Supabase settings.';
        } else if (e.toString().contains('User already exists')) {
          errorMessage =
              'This email is already registered. Please login instead.';
        } else if (e.toString().contains('invalid_credentials')) {
          errorMessage = 'Invalid email or password format.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            duration: const Duration(seconds: 3),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
      setState(() => _isSigningUp = false);
    }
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
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 20),

                            /// Title
                            const Center(
                              child: Text(
                                "Create Account",
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),

                            const SizedBox(height: 40),
                            CustomTextField(
                              controller: fullNameController,
                              label: 'Full Name',
                              prefixIcon: const Icon(Icons.person),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your full name';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            /// EMAIL
                            CustomTextField(
                              controller: emailController,
                              label: 'Email',
                              inputType: TextInputType.emailAddress,
                              prefixIcon: const Icon(Icons.email),
                              validator: (value) {
                                if (value == null || !value.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),
                            CustomTextField(
                              controller: locationController,
                              label: 'Location',
                              onTap: () async {
                                final selectedLocation = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const LocationPickerScreen(),
                                  ),
                                );

                                if (selectedLocation != null) {
                                  locationController.text = selectedLocation;
                                }
                              },

                              prefixIcon: const Icon(Icons.location_on),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Enter your location';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            /// Password
                            CustomPasswordField(
                              hintText: "Password",
                              valid: "Enter password",
                              controller: passwordController,
                              icons: Icons.lock_outline,
                              surfixIcons: Icons.visibility,
                              keyboard: TextInputType.text,
                            ),

                            const SizedBox(height: 16),

                            /// Confirm Password
                            CustomPasswordField(
                              hintText: "Confirm Password",
                              valid: "Confirm password",
                              controller: confirmPasswordController,
                              icons: Icons.lock_outline,
                              surfixIcons: Icons.visibility,
                              keyboard: TextInputType.text,
                            ),

                            const SizedBox(height: 30),

                            /// Sign Up Button
                            _isLoading
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFFE36A17),
                                    ),
                                  )
                                : SizedBox(
                                    height: 56,
                                    child: CustomElevatedButton(
                                      buttonName: "Sign Up",
                                      onPressed: onTapNextButton,
                                    ),
                                  ),

                            const SizedBox(height: 30),

                            /// Login Redirect
                            Center(
                              child: RichText(
                                text: TextSpan(
                                  text: "Already have an account? ",
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: "Login",
                                      style: const TextStyle(
                                        color: AppColors.primaryYellow,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Get.offNamed(LoginScreen.name);
                                        },
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),
                          ],
                        ),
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

  void onTapNextButton() {
    if (_formKey.currentState?.validate() ?? false) {
      if (passwordController.text != confirmPasswordController.text) {
        Get.snackbar(
          "Error",
          "Passwords do not match",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      signUpUser();
    } else {
      Get.snackbar(
        "Error",
        "Please fill in all fields",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
