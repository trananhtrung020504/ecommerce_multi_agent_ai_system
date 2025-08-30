import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/Home/controller/Products_By_Category_Async_Notifier.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/home_screen/product_grid_view.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/product_by_category_screen/grid_shimmer_products.dart';

class ProductsByCategoryScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String nameCategory;
  const ProductsByCategoryScreen({
    super.key,
    required this.categoryId,
    required this.nameCategory,
  });

  @override
  ConsumerState<ProductsByCategoryScreen> createState() =>
      _ProductsByCategoryScreenState();
}

class _ProductsByCategoryScreenState
    extends ConsumerState<ProductsByCategoryScreen> {
  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final products = ref.watch(
      ProductsByCategoryAsyncNotifierProvider(
        ProductsByCategoryParams(categoryId: widget.categoryId, limit: 8),
      ),
    );
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        title: Text(
          widget.nameCategory,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              products.when(
                data: (data) {
                  final products = data.products;
                  if (products.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 100),
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: colors.onSurfaceVariant.withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Chưa có sản phẩm nào',
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return ProductGridView(
                    products: products,
                    colors: colors,
                    isDark: isDark,
                  );
                },
                error: (error, _) => const SizedBox.shrink(),
                loading: () => GridShimmerProducts(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
