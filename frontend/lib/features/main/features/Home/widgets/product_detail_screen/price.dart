import 'package:flutter/material.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';

class Price extends StatelessWidget {
  final Product product;
  final ColorScheme colors;
  const Price({super.key, required this.product, required this.colors});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          product.price.toVND(),
          style: TextStyle(
            fontSize: 16,
            color: colors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
