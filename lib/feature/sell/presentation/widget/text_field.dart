import 'package:book/core/constant/app_color.dart';
import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType inputType;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;

  const CustomTextField({
    required this.controller,
    required this.label,
    this.inputType = TextInputType.text,
    this.readOnly = false,
    this.onTap,
    this.validator,
    this.prefixIcon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: inputType,
      onTap: onTap,
      validator: validator,
      style: const TextStyle(color: Colors.black, fontSize: 16),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: const TextStyle(color: Colors.black),

        // 🔥 Filled background like image
        filled: true,
        fillColor: const Color(0xffFCFBF8),

        prefixIcon: prefixIcon,
        prefixIconColor: AppColors.primaryYellow,

        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 16,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffF0EEE4)),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xffFCFBF8), width: 2),
        ),
      ),
    );
  }
}
