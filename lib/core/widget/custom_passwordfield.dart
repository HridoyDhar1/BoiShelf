import 'package:book/core/constant/app_color.dart';
import 'package:flutter/material.dart';

class CustomPasswordField extends StatefulWidget {
  const CustomPasswordField({
    super.key,
    required this.valid,
    required this.controller,
    required this.icons,
    this.hintText,
    this.labelText,
    this.surfixIcons,
    required this.keyboard,
  });

  final String? labelText;
  final String valid;
  final TextEditingController controller;
  final IconData icons;
  final String? hintText;
  final IconData? surfixIcons;
  final TextInputType keyboard;

  @override
  State<CustomPasswordField> createState() => _CustomPasswordFieldState();
}

class _CustomPasswordFieldState extends State<CustomPasswordField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.surfixIcons != null ? _obscureText : false,
      keyboardType: widget.keyboard,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(color: Colors.black, fontSize: 16),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return widget.valid;
        }
        if (value.length < 8) {
          return "Password must be at least 8 characters";
        }
        return null;
      },
      decoration: InputDecoration(
        hintText: widget.hintText ?? "Password",
        hintStyle: const TextStyle(color: Colors.black),

        // 🔥 Filled background
        filled: true,
        fillColor: const Color(0xffFCFBF8),

        prefixIcon: Icon(widget.icons),
        prefixIconColor: AppColors.primaryYellow,

        suffixIcon: widget.surfixIcons != null
            ? IconButton(
                icon: Icon(
                  _obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.primaryYellow,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText;
                  });
                },
              )
            : null,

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
          borderSide: const BorderSide(color: Color(0xFCFBF8), width: 2),
        ),
      ),
    );
  }
}
