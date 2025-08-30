import 'package:flutter/material.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';
import 'package:laptrinhdidong/common/utils/colors.dart';

class TitleAndAverageScore extends StatelessWidget {
  final Product product;
  const TitleAndAverageScore({super.key,required this.product});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SliverToBoxAdapter(
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: pinkColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: pinkColor, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFFFA500), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      product.averageScore.toStringAsFixed(1),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.onSurface),
                    ),
                  ],
                ),
              )
            ],
          )
      ),
    );
  }
}
