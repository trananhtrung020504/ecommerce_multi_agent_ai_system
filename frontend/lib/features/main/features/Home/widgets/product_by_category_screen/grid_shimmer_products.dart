import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class GridShimmerProducts extends StatelessWidget {
  const GridShimmerProducts({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 20,
        crossAxisSpacing: 8,
        childAspectRatio: 0.7,
      ),
      itemCount: 6,
      itemBuilder: (context, idx) {
        return Shimmer(
            color: Colors.white,
            colorOpacity: 0.2,
            direction: ShimmerDirection.fromLBRT(),
            enabled: true,
            interval: const Duration(milliseconds: 200),
            duration: const Duration(seconds: 3),
            child: Padding(padding: EdgeInsets.all(10),
              child: Container(decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8)
              ),),));
      },
    );
  }
}
