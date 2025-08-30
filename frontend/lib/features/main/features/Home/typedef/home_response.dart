import 'package:flutter/foundation.dart';
import 'package:laptrinhdidong/model/banner/banner_model.dart';
import 'package:laptrinhdidong/model/category/category_model.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

sealed class GetBannersResponse{}

class GetBannersSuccess extends GetBannersResponse{
  final List<BannerModel> banners;

  GetBannersSuccess({required this.banners});
}

class GetBannersFailed extends GetBannersResponse{
  final String message;

  GetBannersFailed({required this.message});
}



sealed class GetCategoryResponse{}

class GetCategorySuccess extends GetCategoryResponse{
  final List<CategoryModel> categories;

  GetCategorySuccess({required this.categories});
}

class GetCategoryFailed extends GetCategoryResponse {
  final String message;
  GetCategoryFailed({required this.message});
}

sealed class GetHomeProductResponse {}

class GetHomeProductSuccess extends GetHomeProductResponse{
  final List<Product> products;

  GetHomeProductSuccess({required this.products});
}

class GetHomeProductFailed extends GetHomeProductResponse {
  final String message;
  GetHomeProductFailed({required this.message});
}

sealed class GetProductsByCategoryResponse {}

class GetProductsByCategorySuccess extends GetProductsByCategoryResponse {
  final List<Product> products;

  GetProductsByCategorySuccess({required this.products});
}

class GetProductsByCategoryFailed extends GetProductsByCategoryResponse{
  final String message;
  GetProductsByCategoryFailed({required this.message});
}

sealed class GetDetailProductResponse {}

class GetDetailProductSuccess extends GetDetailProductResponse{
  final Product product;

  GetDetailProductSuccess({required this.product});
}

class GetDetailProductFailed extends GetDetailProductResponse{
  final String message;
  GetDetailProductFailed({required this.message});
}