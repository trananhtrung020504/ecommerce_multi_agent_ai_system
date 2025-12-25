import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TextFormFieldAuth extends StatelessWidget {
  final TextEditingController controller;
  final TextEditingController? checkMatch;
  final bool isPassword;
  final bool isShowInput;
  final ColorScheme colors;
  final String error;
  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  final String title;
  final bool isReturnPassword;
  final bool isEmail;

  const TextFormFieldAuth({
    super.key,
    required this.controller,
    required this.isPassword,
    required this.isShowInput,
    required this.colors,
    required this.error,
    required this.label,
    required this.icon,
    required this.title,
    this.isReturnPassword = false,
    this.checkMatch,
    this.onTap,
    this.isEmail = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 10),
        TextFormField(

          style: TextStyle(fontSize: 11),
          controller: controller,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          obscureText: isPassword ? isShowInput : false,
          validator: (value) {
            final trimmedValue = value?.trim();
            if (trimmedValue == null || trimmedValue.isEmpty) {
              return error;
            }

            if(isEmail){
              final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');
              if(!emailRegex.hasMatch(controller.text.trim())) return 'Email không hợp lệ';
            }
            if (isReturnPassword) {
              if (trimmedValue != checkMatch!.text.trim()) {
                return error;
              }
            }
            return null;
          },
          decoration: InputDecoration(
            errorStyle: TextStyle(color: const Color(0xFFFF0000)),
            contentPadding: EdgeInsets.symmetric(horizontal: 8),
            label: Text(
              label,
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
            floatingLabelBehavior: FloatingLabelBehavior.auto,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(0),
              borderSide: BorderSide(color: colors.onSecondaryFixedVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: colors.onSecondaryFixedVariant),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: colors.onSecondaryFixedVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: colors.onSecondaryFixedVariant),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: colors.onSecondaryFixedVariant),
            ),

            suffixIcon: isPassword
                ? IconButton(
                    onPressed: onTap,
                    icon: Icon(icon, size: 20, color: colors.onSurfaceVariant),
                  )
                : Icon(icon, size: 20, color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
