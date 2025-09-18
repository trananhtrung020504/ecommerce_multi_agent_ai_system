import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller_async_notifier.dart';
import 'package:laptrinhdidong/go_route_names.dart';

class CheckoutButton extends StatelessWidget {
  final bool isDark;
  const CheckoutButton({super.key,required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (){
        context.pushNamed(GoRouteNames.orderConfirmScreen);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 24),
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          color: isDark ? Colors.pink : Colors.pink.shade400,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.money, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Thanh toán ngay',
              style: TextStyle(color: Colors.white, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
