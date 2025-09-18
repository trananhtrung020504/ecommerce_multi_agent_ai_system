import 'package:flutter/material.dart';

class VoucherTextField extends StatelessWidget {
  final TextEditingController voucherController;
  final bool isDark;
  const VoucherTextField({super.key,required this.voucherController, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextField(
        controller: voucherController,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
              color: !isDark
                  ? Colors.grey.shade300
                  : Colors.grey.shade500,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
              color: !isDark
                  ? Colors.grey.shade300
                  : Colors.grey.shade500,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
              color: !isDark
                  ? Colors.grey.shade300
                  : Colors.grey.shade500,
            ),
          ),
          floatingLabelBehavior:
          FloatingLabelBehavior.auto,
          label: Text(
            "Nhập mã ưu đãi...",
            style: TextStyle(
              fontSize: 12,
              color: !isDark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }
}
