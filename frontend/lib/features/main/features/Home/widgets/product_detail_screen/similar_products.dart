import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

class SimilarProducts extends StatelessWidget {
  final List<Product> products;

  const SimilarProducts({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sản phẩm tương tự'),
            SizedBox(height: 12),
            SizedBox(
              height: 170,
              child: ListView.builder(
                itemCount: products.length,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, idx) {
                  return Container(
                    width: 137,
                    margin: EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: products[idx].media[0].source,
                            fit: BoxFit.cover,
                            fadeInCurve: Curves.easeInOut,
                            fadeInDuration: const Duration(milliseconds: 500),
                            placeholder: (context, url) =>
                                Center(child: CircularProgressIndicator()),
                          ),
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            SizedBox(width: 4),
                            Expanded(
                              child: _buildTitleTest(name: products[idx].name),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildTitleTest({required String name}) {
  return Text(
    name,
    overflow: TextOverflow.ellipsis,
    maxLines: 1,
    style: TextStyle(fontSize: 12),
  );
}
