import 'package:flutter/material.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

class Description extends StatefulWidget {
  final Product product;
  final ColorScheme colors;
  final bool isDark;
  const Description({super.key,required this.product,required this.colors,required this.isDark});

  @override
  State<Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<Description> {
  bool _isShowDescription = false;
  @override
  Widget build(BuildContext context) {
    final description = widget.product.descriptions;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            SizedBox(height: 4),

            if(description.isNotEmpty)
              Text(
                'Chi tiết sản phẩm',
                style: TextStyle(
                  color: widget.isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),

            _buildDescription(
                description: widget.product.descriptions,
                colors: widget.colors,
                isDark: widget.isDark,
              isShowDescription: _isShowDescription,
            ),



            SizedBox(height: 12),

            if(description.isNotEmpty)
              Center(
                child: GestureDetector(
                  onTap: () {
                    _isShowDescription = !_isShowDescription;
                    if (!mounted) return;
                    setState(() {});
                  },
                  child: Column(
                    children: [
                      _isShowDescription
                          ? Icon(Icons.keyboard_arrow_up, size: 26)
                          : Icon(Icons.keyboard_arrow_down, size: 26),
                      Text(
                        _isShowDescription ? "Thu gọn" : "Mở rộng",
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


Widget _buildDescription({
  required List<String> description,
  required ColorScheme colors,
  required bool isDark,
  required bool isShowDescription,
}) {
  return description.isEmpty ? SizedBox.shrink() : Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ...List.generate(isShowDescription ? description.length : description.length > 3 ? 3 : 1, (idx) {
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20,vertical: 8),
              child: Text(
                "• ${description[idx]}",
                style: TextStyle(fontSize: 12, color: isDark ? Colors.white : Colors.black,fontWeight: FontWeight.w400),
              ),
            ),
          ],
        );
      }),
    ],
  );
}