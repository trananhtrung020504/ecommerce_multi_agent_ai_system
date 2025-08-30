

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Home/repository/home_repository.dart';
import 'package:laptrinhdidong/features/main/features/Home/typedef/home_response.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';
import 'package:laptrinhdidong/model/review/review_model.dart';

final HomeControllerProvider = Provider((ref) {
  final repo = ref.read(HomeRepositoryProvider);
  return HomeController(repo: repo);
});

final GetBannersFutureProvider = FutureProvider<GetBannersResponse>((ref) {
  final homeController = ref.read(HomeControllerProvider);
  return homeController.getBannersController();
});

final GetCategoriesFutureProvider = FutureProvider((ref) {
  final homeController = ref.read(HomeControllerProvider);
  return homeController.getCategoriesController();
});

final GetHomeProductFutureProvider = FutureProvider((ref) {
  final homeController = ref.read(HomeControllerProvider);
  return homeController.getHomeProductsController();
});

final GetDetailProductFutureProvider = FutureProvider.family<GetDetailProductResponse,String>((ref,productId) {
  final homeController = ref.read(HomeControllerProvider);
  return homeController.getDetailProductController(productId: productId);
});

final GetProductReviewsFutureProvider = FutureProvider.family<ProductReviewsResponse?, String>((ref, productId) {
  final homeController = ref.read(HomeControllerProvider);
  return homeController.getProductReviewsController(productId: productId);
});

class HomeController {
  final HomeRepository repo;


  HomeController({required this.repo});

  Future<GetBannersResponse> getBannersController(){
    return repo.getBannersRepository();
  }

  Future<GetCategoryResponse> getCategoriesController () {
    return repo.getCategoriesRepository();
  }

  Future<GetHomeProductResponse> getHomeProductsController () {
    return repo.getHomeProductRepository();
  }

  Future<GetProductsByCategoryResponse> getProductsByCategoryController({required String categoryId,required int pages, required int limit}) {
    return repo.getProductsByCategoryRepository(categoryId: categoryId,pages: pages,limit: limit);
  }

  Future<GetDetailProductResponse> getDetailProductController ({required String productId}) {
    return repo.getDetailProductRepository(productId: productId);
  }

  Future<ProductReviewsResponse?> getProductReviewsController({required String productId}) {
    return repo.getProductReviewsRepository(productId: productId);
  }

}