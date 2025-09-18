import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/model/cart/cart_model.dart';

class CartPriceSummary extends StatelessWidget {
  final CartModel cart;
  final bool isDark;

  const CartPriceSummary({super.key, required this.isDark, required this.cart});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...List.generate(4, (idx) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  idx == 0
                      ? "Tạm tính"
                      : idx == 1
                      ? "Phí vận chuyển"
                      : idx == 2
                      ? 'Tổng xu trước khi giảm'
                      : "Giảm giá",
                  style: TextStyle(
                    fontSize: 11,
                    color: !isDark ? Colors.black : Colors.white,
                  ),
                ),
                Text(
                  idx == 0
                      ? cart.beforePrice.toVND()
                      : idx == 1
                      ? cart.shipping?.price.toVND() ?? 0.toVND()
                      : idx == 2
                      ? (cart.beforePrice + (cart.shipping?.price ?? 0)).toVND()
                      : cart.discountPrice.toVND(),
                  style: TextStyle(
                    fontSize: 12,
                    color: !isDark
                        ? (idx == 3
                        ? Colors.pink.shade600
                        : Colors.grey.shade500)
                        : (idx == 3 ? Colors.pink : Colors.grey.shade400),
                    fontWeight: !isDark
                        ? (idx == 3 ? FontWeight.bold : FontWeight.normal)
                        : (idx == 3 ? FontWeight.normal : FontWeight.normal),
                  ),
                ),
              ],
            ),
          );
        }),
        SizedBox(height: 20),
        Divider(
          height: 1,
          color: !isDark ? Colors.grey.shade200 : Colors.grey.shade800,
        ),
        SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tổng cộng',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            Text(
              cart.afterPrice.toVND(),
              style: TextStyle(
                color: Colors.pink,
                fontWeight: !isDark ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
        SizedBox(height: 70),
      ],
    );
  }
}
