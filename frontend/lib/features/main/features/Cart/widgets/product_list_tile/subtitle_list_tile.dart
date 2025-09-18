import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller_async_notifier.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

class SubtitleListTile extends ConsumerWidget {
  final Product product;
  final bool isDark;
  final int quantity;
  final bool isUpdatingCart;

  const SubtitleListTile({
    super.key,
    required this.product,
    required this.isDark,
    required this.quantity,
    required this.isUpdatingCart,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartController = ref.read(CartStateAsyncNotifierProvider.notifier);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        Text(
          product.price.toVND(),
          style: TextStyle(
              color: Colors.pink.shade300,
              fontSize: 14,
              fontWeight: FontWeight.bold
          ),
        ),


        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isDark ? Colors.black26 : Colors.grey.shade200,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [

              _buildQtyButton(
                onTap: () {



                  if(quantity - 1 <= 0) {
                    return showSnackbarCustom(context: context, text: 'Số lượng sản phẩm > 0');
                  }
                  cartController.decreaseLocalQuantity(product.productId, context);
                },
                isDark: isDark,
                isUpdating: isUpdatingCart,
                icon: Icons.horizontal_rule,
                isMinus: true,
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  quantity.toString(),
                  style: TextStyle(fontWeight: FontWeight.bold,fontSize: 12,color: isDark ? Colors.white : Colors.pink),
                ),
              ),


              _buildQtyButton(
                onTap: () {
                  if(quantity + 1 > product.stock) {
                    return showSnackbarCustom(context: context, text: 'Chỉ còn ${product.stock} sản phẩm');
                  }
                  cartController.increaseLocalQuantity(product.productId, context);
                },
                isDark: isDark,
                isUpdating: isUpdatingCart,
                icon: Icons.add,
                isMinus: false,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQtyButton({
    required VoidCallback onTap,
    required bool isDark,
    required bool isUpdating,
    required IconData icon,
    required bool isMinus,
  }) {
    return GestureDetector(
      onTap: isUpdating ? null : onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isMinus
              ? (isDark ? Colors.grey.shade800 : Colors.white)
              : (isDark ? Colors.pink.shade400 : Colors.pink.shade400),
        ),
        child: isUpdating
            ? Center(
          child: SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: isMinus ? Colors.grey : Colors.white,
            ),
          ),
        )
            : Icon(
          icon,
          size: 16,
          color: isMinus
              ? (isDark ? Colors.white : Colors.black)
              : Colors.white,
        ),
      ),
    );
  }
}