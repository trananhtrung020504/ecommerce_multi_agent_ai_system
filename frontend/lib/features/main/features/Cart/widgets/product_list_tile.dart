import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/product_list_tile/image_list_tile.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/product_list_tile/subtitle_list_tile.dart';
import 'package:laptrinhdidong/features/main/features/Cart/widgets/product_list_tile/title_list_tile.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';
class ProductListTile extends ConsumerWidget {
  final Product product;
  final bool isDark;
  final int quantity;
  final bool isUpdating;

  const ProductListTile({
    super.key,
    required this.product,
    required this.isDark,
    required this.quantity,
    required this.isUpdating,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 14.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          SizedBox(
            width: 70,
            height: 70,
            child: ImageListTile(product: product),
          ),

          const SizedBox(width: 12),


          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                TitleListTile(product: product),

                const SizedBox(height: 8),


                SubtitleListTile(
                  product: product,
                  isDark: isDark,
                  quantity: quantity,
                  isUpdatingCart: isUpdating,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
