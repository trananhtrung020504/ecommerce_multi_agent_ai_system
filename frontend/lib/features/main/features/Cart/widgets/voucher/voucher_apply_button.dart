import 'package:flutter/material.dart';

class VoucherApplyButton extends StatelessWidget {
  final Future<void> Function() onTap;
  final bool isFetchingVoucher;
  final bool isDark;
  const VoucherApplyButton({super.key,required this.onTap,required this.isFetchingVoucher,required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: isFetchingVoucher
          ? Container(
        width: 70,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.pink,
          borderRadius: BorderRadius.circular(
            15,
          ),
        ),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        ),
      )
          : Container(
        width: 70,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.pink,
          borderRadius: BorderRadius.circular(
            15,
          ),
        ),
        child: Center(
          child: Text(
            'Áp dụng',
            style: TextStyle(
              color: isDark
                  ? Colors.white
                  : Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );

  }
}
