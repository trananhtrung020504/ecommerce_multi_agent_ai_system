import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/common/widgets/theme_toggle.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_quantity_async_notifier.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

class AppBarProductDetail extends ConsumerStatefulWidget {
  final Product product;
  final Widget icon;
  const AppBarProductDetail({
    super.key,
    required this.product,
    required this.icon,
  });

  @override
  ConsumerState<AppBarProductDetail> createState() => _AppBarProductDetailState();
}

class _AppBarProductDetailState extends ConsumerState<AppBarProductDetail> {
  @override
  Widget build(BuildContext context) {
    final totalProducts = ref.watch(CartQuantityAsyncNotifierProvider);
    final product = widget.product;
    return SliverAppBar(
      floating: true,
      automaticallyImplyLeading: false,
      toolbarHeight: 30,
      expandedHeight: 281,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          children: [
            Container(
              width: double.infinity,
              child: AspectRatio(
                aspectRatio: 1,
                child: CachedNetworkImage(
                  imageUrl: product.media[0].source,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Center(child: CircularProgressIndicator()),
                  fadeInCurve: Curves.easeInOut,
                  fadeInDuration: const Duration(milliseconds: 500),
                ),
              ),
            ),
            Stack(
              children: [
                Positioned(
                  top: 20,
                  left: 12,
                  child: Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        context.pop();
                      },
                      child: Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                ),


                Positioned(top: 20, right: 20, child: GestureDetector(
                  onTap: (){
                    context.pushNamed(GoRouteNames.cart);
                  },
                  child:widget.icon ,
                )),

              ],
            ),
          ],
        ),
      ),
    );
  }
}
