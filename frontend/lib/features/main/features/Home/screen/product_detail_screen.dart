import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_quantity_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Cart/typedef/cart_response.dart';
import 'package:laptrinhdidong/features/main/features/Home/controller/home_controller.dart';
import 'package:laptrinhdidong/features/main/features/Home/typedef/home_response.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/product_detail_screen/app_bar_product_detail.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/product_detail_screen/description.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/product_detail_screen/price.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/product_detail_screen/product_created_by.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/product_detail_screen/title_and_average_score.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/product_detail_screen/product_reviews_widget.dart';

class ProductDetailInformation {
  final String productId;
  ProductDetailInformation({required this.productId});
}

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  bool isShowDescription = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.read(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;
    final product =
        ref.watch(GetDetailProductFutureProvider(widget.productId));
    final cartAsyncController =
        ref.read(CartStateAsyncNotifierProvider.notifier);

    return SafeArea(
      child: Scaffold(
          backgroundColor: colors.surface,
          body: product.when(
            data: (data) {
              if (data is GetDetailProductSuccess) {
                final product = data.product;
                return Stack(
                  children: [
                    CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        AppBarProductDetail(
                          product: product,
                          icon: Icon(
                            Icons.shopping_bag_rounded,
                            color: colors.onSurface,
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 16)),
                        TitleAndAverageScore(product: product),
                        const SliverToBoxAdapter(child: SizedBox(height: 10)),
                        Price(product: product, colors: colors),
                        const SliverToBoxAdapter(child: SizedBox(height: 20)),
                        Description(
                          product: product,
                          colors: colors,
                          isDark: isDark,
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 20)),
                        ProductCreatedBy(
                          product: product,
                          isDark: isDark,
                          colors: colors,
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),


                        SliverToBoxAdapter(
                          child: ProductReviewsWidget(
                            productId: widget.productId,
                          ),
                        ),

                        const SliverToBoxAdapter(child: SizedBox(height: 100)),
                      ],
                    ),


                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF6BCB).withValues(alpha: 0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              try {
                                await cartAsyncController.addToCart(
                                  productId: widget.productId,
                                  context: context,
                                );
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('✓ Thêm vào giỏ hàng thành công', style: TextStyle(color: Colors.white)),
                                      backgroundColor: Color(0xFF10B981),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Lỗi: ${e.toString()}', style: const TextStyle(color: Colors.white)),
                                      backgroundColor: Colors.red,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                }
                              }
                            },
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.shopping_bag_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Thêm vào giỏ hàng',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Lỗi khi lấy thông tin sản phẩm',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                );
              }
            },
            error: (context, err) => Center(
              child: Text(
                'Lỗi khi lấy thông tin sản phẩm: $err',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
            loading: () => Center(
              child: CircularProgressIndicator(
                color: const Color(0xFFFF6BCB),
                strokeWidth: 2,
              ),
            ),
          ),
        ),
    );
  }
}
