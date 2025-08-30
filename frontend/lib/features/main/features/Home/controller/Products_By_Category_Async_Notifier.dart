import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:laptrinhdidong/features/main/features/Home/controller/home_controller.dart';
import 'package:laptrinhdidong/features/main/features/Home/typedef/home_response.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

class ProductsByCategoryParams  {
  final String categoryId;
  final int limit;

  ProductsByCategoryParams({required this.categoryId,required this.limit});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ProductsByCategoryParams &&
              categoryId == other.categoryId &&
              limit == other.limit;

  @override
  int get hashCode => Object.hash(categoryId, limit);
}

class ProductsByCategoryState {
  final String categoryId;
  final int pages;
  final List<Product> products;
  final bool hasMore;

  ProductsByCategoryState({
    required this.categoryId,
    required this.products,
    required this.pages,
    required this.hasMore,
  });

  ProductsByCategoryState copyWith({
    String? categoryId,
    int? pages,
    List<Product>? products,
    bool? hasMore,
  }) {
    return ProductsByCategoryState(
      categoryId: categoryId ?? this.categoryId,
      pages: pages ?? this.pages,
      products: products ?? this.products,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}


class ProductsByCategoryAsyncNotifier extends AsyncNotifier<ProductsByCategoryState> {


  ProductsByCategoryAsyncNotifier(this.args);
  final ProductsByCategoryParams args;


  @override
  FutureOr<ProductsByCategoryState> build() async {
    print("BUILD CALLED for ${args.categoryId}");

    final res = await ref
        .read(HomeControllerProvider)
        .getProductsByCategoryController(
      categoryId: args.categoryId,
      pages: 1,
      limit: args.limit,
    );

    final products = res is GetProductsByCategorySuccess ? res.products : <Product>[];
    final hasMore = products.isNotEmpty;

    return ProductsByCategoryState(categoryId: args.categoryId, products: products, pages: 1, hasMore: hasMore);
  }

  Future<void> getNextPageProductsByCategory() async {

    final currentState = state.value;


    if (currentState == null) return;
    final nextPage = currentState.pages + 1;
    final currentCategoryId = currentState.categoryId;





    final res = await ref
        .read(HomeControllerProvider)
        .getProductsByCategoryController(
          categoryId: currentCategoryId,
          pages: nextPage,
          limit: 8,
        );

    if (res is GetProductsByCategorySuccess) {
      final newProducts = res.products;
      if (newProducts.isEmpty) {
        AsyncData(currentState.copyWith(hasMore: false));
      } else {
        state = AsyncData(
          currentState.copyWith(
            pages: nextPage,
            products: [...currentState.products, ...newProducts],
            categoryId: currentState.categoryId,
            hasMore: true,
          ),
        );
      }
    } else {
      AsyncData(
        currentState.copyWith(
          products: currentState.products,
          categoryId: currentState.categoryId,
          pages: currentState.pages,
          hasMore: false,
        ),
      );
    }
  }
}



















final ProductsByCategoryAsyncNotifierProvider =
    AsyncNotifierProvider.family<
      ProductsByCategoryAsyncNotifier,
      ProductsByCategoryState,
      ProductsByCategoryParams
    >(ProductsByCategoryAsyncNotifier.new);
