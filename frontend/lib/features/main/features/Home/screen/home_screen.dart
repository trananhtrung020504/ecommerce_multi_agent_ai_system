import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/auth/state/user.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_quantity_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Home/controller/Products_By_Category_Async_Notifier.dart';
import 'package:laptrinhdidong/features/main/features/Home/controller/home_controller.dart';
import 'package:laptrinhdidong/features/main/features/Home/state/state.dart';
import 'package:laptrinhdidong/features/main/features/Home/typedef/home_response.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/home_screen/banners.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/home_screen/categories.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/home_screen/footer.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/home_screen/header.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/home_screen/product_grid_view.dart';
import 'package:laptrinhdidong/features/main/features/Home/widgets/home_screen/search_content.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:laptrinhdidong/model/category/category_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isShowDetailProductCategory = false;

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.watch(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;
    final banners = ref.watch(GetBannersFutureProvider);
    final categories = ref.watch(GetCategoriesFutureProvider);
    final selectedCategoryId = ref.watch(SelectedCategoryId);

    final productsByCategories = ref.watch(
      ProductsByCategoryAsyncNotifierProvider(
        ProductsByCategoryParams(categoryId: selectedCategoryId, limit: 8),
      ),
    );

    final cartQuantityAsync = ref.watch(CartQuantityAsyncNotifierProvider);

    return SafeArea(
      child: Scaffold(
        backgroundColor: colors.surface,
        body: cartQuantityAsync.when(
          data: (state) {
            final totalProductsInCart = state.totalProducts;
            return _buildHomeScreenMainContent(
              ref: ref,
              formKey: _formKey,
              isDark: isDark,
              colors: colors,
              totalProductsInCart: totalProductsInCart,
              banners: banners,
              categories: categories,
              productsByCategories: productsByCategories,
              isShowDetailProductCategory: isShowDetailProductCategory,
              setState: setState,
              context: context,
              selectedCategoryId: selectedCategoryId,
            );
          },
          error: (_, _) {
            final totalProductsInCart = 0;
            return _buildHomeScreenMainContent(
              ref: ref,
              formKey: _formKey,
              isDark: isDark,
              colors: colors,
              totalProductsInCart: totalProductsInCart,
              banners: banners,
              categories: categories,
              productsByCategories: productsByCategories,
              isShowDetailProductCategory: isShowDetailProductCategory,
              setState: setState,
              context: context,
              selectedCategoryId: selectedCategoryId,
            );
          },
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

Widget _buildHomeScreenMainContent({
  required WidgetRef ref,
  required GlobalKey formKey,
  required bool isDark,
  required ColorScheme colors,
  required int totalProductsInCart,
  required AsyncValue<GetBannersResponse> banners,
  required AsyncValue<GetCategoryResponse> categories,
  required AsyncValue<ProductsByCategoryState> productsByCategories,
  required bool isShowDetailProductCategory,
  required void setState(void Function() fn),
  required BuildContext context,
  required String selectedCategoryId,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: RefreshIndicator(
      onRefresh: () async {

        ref.refresh(ProductsByCategoryAsyncNotifierProvider(
          ProductsByCategoryParams(categoryId: selectedCategoryId, limit: 8),
        ));

        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Header(
            userId: ref.read(UserNotifierStateProvider).value!.user!.id,
            totalProductsInCart: totalProductsInCart,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          SearchContent(formKey: formKey, colors: colors, isDark: isDark, context: context),
          const SizedBox(height: 20),


          banners.when(
            data: (data) {
              if (data is GetBannersSuccess && data.banners.isNotEmpty) {
                return Banners(banners: data.banners);
              }
              return const SizedBox.shrink();
            },
            error: (error, _) => const SizedBox.shrink(),
            loading: () => _buildShimmerBanner(isDark),
          ),

          const SizedBox(height: 24),


          _buildSectionHeader(title: 'Danh mục', colors: colors),
          const SizedBox(height: 12),
          categories.when(
            data: (data) {
              if (data is GetCategorySuccess && data.categories.isNotEmpty) {
                isShowDetailProductCategory = true;
                setState(() {});
                return Categories(
                  curCateId: selectedCategoryId,
                  isDark: isDark,
                  categories: data.categories,
                  colors: colors,
                );
              }
              return const SizedBox.shrink();
            },
            error: (error, _) => const SizedBox.shrink(),
            loading: () => _buildShimmerCategories(isDark),
          ),
          const SizedBox(height: 24),


          _buildSectionHeader(title: 'Sản phẩm nổi bật', colors: colors),
          const SizedBox(height: 12),
          productsByCategories.when(
            data: (data) {
              if (data.products.isNotEmpty) {
                return ProductGridView(
                  colors: colors,
                  products: data.products,
                  isDark: isDark,
                );
              }
              return const SizedBox.shrink();
            },
            error: (error, _) => const SizedBox.shrink(),
            loading: () => _buildShimmerGrid(isDark),
          ),


          categories.when(
            data: (data) {
              if (data is GetCategorySuccess && data.categories.isNotEmpty) {
                final categories = data.categories;
                return productsByCategories.when(
                  data: (data) {
                    if (data.products.isNotEmpty) {
                      return _buildButtonViewDetail(
                        context: context,
                        categoryId: selectedCategoryId,
                        isDark: isDark,
                        categories: categories,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  error: (error, _) => const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                );
              }
              return const SizedBox.shrink();
            },
            error: (error, _) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
          ),

          const SizedBox(height: 32),
          Footer(colors: colors, isDark: isDark),
          const SizedBox(height: 80),
        ],
      ),
      ),
    ),
  );
}

Widget _buildSectionHeader({required String title, required ColorScheme colors}) {
  return Row(
    children: [
      Container(
        width: 4,
        height: 20,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: colors.onSurface,
        ),
      ),
    ],
  );
}

Widget _buildButtonViewDetail({
  required BuildContext context,
  required String categoryId,
  required bool isDark,
  required List<CategoryModel> categories,
}) {
  return GestureDetector(
    onTap: () {
      context.pushNamed(GoRouteNames.productsByCategory, pathParameters: {
        'categoryId': categoryId,
        "nameCategory":
            categories.where((cate) => cate.id == categoryId).first.name,
      });
    },
    child: Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6BCB).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Xem tất cả',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
          ],
        ),
      ),
    ),
  );
}

Widget _buildShimmerBanner(bool isDark) {
  return Container(
    height: 180,
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF161B22) : const Color(0xFFF0F0F0),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );
}

Widget _buildShimmerCategories(bool isDark) {
  return SizedBox(
    height: 44,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 4,
      itemBuilder: (context, idx) {
        return Container(
          width: 80,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF161B22) : const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(22),
          ),
        );
      },
    ),
  );
}

Widget _buildShimmerGrid(bool isDark) {
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      childAspectRatio: 0.62,
      crossAxisSpacing: 12,
      mainAxisSpacing: 14,
    ),
    itemCount: 4,
    itemBuilder: (context, idx) {
      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161B22) : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(16),
        ),
      );
    },
  );
}