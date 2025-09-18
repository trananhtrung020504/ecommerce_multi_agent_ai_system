import 'package:flutter/material.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

class TitleListTile extends StatelessWidget {
  final Product product;
  const TitleListTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: TextStyle(fontSize: 12),
        ),
        Text(
          product.size,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade400,
          ),
        ),
      ],
    );
  }
}
