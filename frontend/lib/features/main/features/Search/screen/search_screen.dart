import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/features/main/features/Home/controller/home_controller.dart';
import 'package:laptrinhdidong/features/main/features/Home/typedef/home_response.dart';
import 'package:laptrinhdidong/features/main/features/Search/controller/search_controller.dart';
import 'package:laptrinhdidong/features/main/features/Search/typedef/search_response.dart';
import 'package:laptrinhdidong/go_route_names.dart';
import 'package:cached_network_image/cached_network_image.dart';


const List<String> SUGGESTED_KEYWORDS = [
  'Mèo',
  'Mèo lông dài',
  'Mèo con',
  'Gấu bông',
  'Thỏ',
  'Chó',
];

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController searchController;
  String _searchQuery = '';
  int _currentPage = 1;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
  }

  @override
  void dispose() {
    searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = value;
        _currentPage = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        ref.read(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    final colors = Theme.of(context).colorScheme;
    final homeProducts = ref.watch(GetHomeProductFutureProvider);


    return SafeArea(
      child: Scaffold(
        backgroundColor: colors.surface,
        body: Stack(
          children: [

            if (_searchQuery.isEmpty)
              SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 70),


                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tìm kiếm phổ biến',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: SUGGESTED_KEYWORDS.map((keyword) {
                              return GestureDetector(
                                onTap: () {
                                  searchController.text = keyword;
                                  _onSearchChanged(keyword);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFFFF6BCB),
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    keyword,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFFFF6BCB),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),


                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sản phẩm gợi ý',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          homeProducts.when(
                            data: (data) {
                              if (data is GetHomeProductSuccess) {
                                final products = (data as GetHomeProductSuccess).products.take(6).toList();
                                return GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.62,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 14,
                                  ),
                                  itemCount: products.length,
                                  itemBuilder: (context, index) {
                                    final product = products[index];
                                    return _buildProductCard(
                                      product,
                                      colors,
                                      isDark,
                                    );
                                  },
                                );
                              }
                              return const SizedBox.shrink();
                            },
                            loading: () => Center(
                              child: CircularProgressIndicator(
                                color: const Color(0xFFFF6BCB),
                              ),
                            ),
                            error: (_, __) => const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),


            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(12),
                color: colors.surface,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Icon(Icons.arrow_back, color: colors.onSurface),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Tìm kiếm sản phẩm...',
                          hintStyle: TextStyle(color: colors.onSurfaceVariant),
                          prefixIcon: Icon(
                            Icons.search,
                            color: colors.onSurfaceVariant,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    searchController.clear();
                                    _debounceTimer?.cancel();
                                    setState(() {
                                      _searchQuery = '';
                                      _currentPage = 1;
                                    });
                                  },
                                  child: Icon(
                                    Icons.close,
                                    color: colors.onSurfaceVariant,
                                  ),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: colors.outlineVariant,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        style: TextStyle(color: colors.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),


            if (_searchQuery.isNotEmpty)
              _buildSearchResultsOverlay(colors, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(dynamic product, ColorScheme colors, bool isDark) {
    const String errorGetImageProduct = 'https://res.cloudinary.com/dtyhhlovk/image/upload/v1771037346/1_abbfst.jpg';

    return GestureDetector(
      onTap: () {
        context.pushNamed(
          GoRouteNames.productDetail,
          pathParameters: {'productId': product.productId},
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF161B22) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.3)
                  : Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          border: isDark
              ? Border.all(color: const Color(0xFF30363D).withValues(alpha: 0.5))
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: SizedBox(
                      width: double.infinity,
                      child: CachedNetworkImage(
                        imageUrl: product.media.isEmpty
                            ? errorGetImageProduct
                            : product.media[0].source,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: isDark ? const Color(0xFF21262D) : const Color(0xFFF6F8FA),
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        fadeInCurve: Curves.easeInOut,
                        fadeInDuration: const Duration(milliseconds: 300),
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 40,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            (isDark ? const Color(0xFF161B22) : Colors.white).withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded, size: 12, color: Color(0xFFFFD700)),
                          const SizedBox(width: 2),
                          Text(
                            product.averageScore.toStringAsFixed(1),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: colors.onSurface,
                        height: 1.3,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6BCB), Color(0xFFA855F7)],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${product.price} xu',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.remove_red_eye_outlined,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          product.viewCount.toString(),
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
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

  Widget _buildSearchResultsOverlay(ColorScheme colors, bool isDark) {
    final searchResults = ref.watch(
      SearchFutureProvider((_searchQuery, _currentPage)),
    );

    return Positioned(
      top: 70,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        color: colors.surface,
        child: searchResults.when(
          data: (response) => _buildSearchData(response, colors, isDark),
          loading: () => Center(
            child: CircularProgressIndicator(
              color: const Color(0xFFFF6BCB),
            ),
          ),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: colors.error,
                ),
                const SizedBox(height: 12),
                Text(
                  'Lỗi khi tìm kiếm',
                  style: TextStyle(color: colors.error),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchData(SearchResponse response, ColorScheme colors, bool isDark) {
    if (response is SearchSuccess) {
      if (response.products.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 64,
                color: colors.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'Không tìm thấy sản phẩm',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(
              'Tìm thấy ${response.totalDocuments} sản phẩm',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
              ),
              padding: const EdgeInsets.all(12),
              itemCount: response.products.length,
              itemBuilder: (context, index) {
                final product = response.products[index];
                return _buildProductCard(product, colors, isDark);
              },
            ),
          ),
          if (response.totalPages > 1)
            _buildPaginationControls(response, colors),
        ],
      );
    }

    if (response is SearchFailed) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: colors.error,
            ),
            const SizedBox(height: 12),
            Text(
              response.message,
              style: TextStyle(color: colors.error),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return const SizedBox();
  }

  Widget _buildPaginationControls(SearchSuccess response, ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_currentPage > 1)
            ElevatedButton.icon(
              onPressed: () {
                setState(() => _currentPage--);
              },
              icon: const Icon(Icons.arrow_back_ios, size: 14),
              label: const Text('Trước'),
            )
          else
            ElevatedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.arrow_back_ios, size: 14),
              label: const Text('Trước'),
            ),
          const SizedBox(width: 12),
          Text(
            'Trang ${response.currentPage}/${response.totalPages}',
            style: TextStyle(color: colors.onSurface),
          ),
          const SizedBox(width: 12),
          if (_currentPage < response.totalPages)
            ElevatedButton.icon(
              onPressed: () {
                setState(() => _currentPage++);
              },
              icon: const Icon(Icons.arrow_forward_ios, size: 14),
              label: const Text('Tiếp'),
            )
          else
            ElevatedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.arrow_forward_ios, size: 14),
              label: const Text('Tiếp'),
            ),
        ],
      ),
    );
  }
}
