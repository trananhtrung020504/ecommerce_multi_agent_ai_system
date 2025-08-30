
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/model/banner/banner_model.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';
import 'package:laptrinhdidong/model/category/category_model.dart';
import 'package:laptrinhdidong/model/review/review_model.dart';
import 'package:laptrinhdidong/features/main/features/Home/typedef/home_response.dart';

final HomeRepositoryProvider = Provider<HomeRepository>((ref)  {
    final dio = ref.read(DioClientProvider);
    return HomeRepository(dio: dio);
});

class HomeRepository {
  final Dio dio;

  HomeRepository({required this.dio});

  Future<GetBannersResponse> getBannersRepository () async {
    try{
      final res = await dio.get('/banner');

      final resData = res.data;

      print('Status code getBanner: ${res.statusCode}');
      print('Dữ liệu trả về khi  getBanner: $resData');

      final checkCondition = res.statusCode == 200 && resData['banners'] is List;
      if(checkCondition){
        final banners = (resData['banners'] as List).map((banner) => BannerModel.fromMap(banner)).toList();
        return GetBannersSuccess(banners: banners);
      }

      return GetBannersFailed(message: 'Dữ liệu trả về không đúng định dạng');
    } on DioException catch(e,stackStrace) {
      print('Lỗi khi lấy banner');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackStrace');
      print('RuntimeType: ${e.runtimeType}');
      final resData = e.response?.data;
      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message = resData['message'];
        return GetBannersFailed(message: message);
      }else {
        return GetBannersFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e,stackTrace) {
      print('Lỗi khi lấy banner');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetBannersFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<GetCategoryResponse> getCategoriesRepository () async {
    try{
      final res = await dio.get('/category');

      final resData = res.data;

      print('Get Category: Data ->  $resData');

      final checkCondition = res.statusCode == 200 && resData['categories'] is List;

      if(checkCondition) {
        final categories = (resData['categories'] as List).map((category) => CategoryModel.fromJson(category)).toList();

        return GetCategorySuccess(categories: categories);
      }


      return GetCategoryFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi lấy Categories');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      final resData = e.response?.data;
      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message = resData['message'];
        return GetCategoryFailed(message: message);
      }else {
        return GetCategoryFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e,stackTrace) {
      print('Lỗi khi lấy categories');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetCategoryFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<GetHomeProductResponse> getHomeProductRepository() async {
    try{
      final res = await dio.get('/products/home');

      final resData = res.data;

      print('Get Home-Products: Data ->  $resData');

      final checkCondition = res.statusCode == 200 && resData['products'] is List;

      if(checkCondition) {
        final products = (resData['products'] as List).map((product) => Product.fromJson(product)).toList();

        return GetHomeProductSuccess(products: products);
      }


      return GetHomeProductFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi lấy Home-Product');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      final resData = e.response?.data;
      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message = resData['message'];
        return GetHomeProductFailed(message: message);
      }else {
        return GetHomeProductFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e,stackTrace) {
      print('Lỗi khi lấy Home-Product');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetHomeProductFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<GetProductsByCategoryResponse> getProductsByCategoryRepository({required String categoryId,required int pages, required int limit}) async {
    try{
      print('cxz: api/products/category/$categoryId?pages=$pages&limit=$limit');
      final res = await dio.get('/products/category/$categoryId?pages=$pages&limit=$limit');

      final resData = res.data;

      print('Get Product-By-Category: Data ->  $resData');

      final checkCondition = res.statusCode == 200 && resData['products'] is List;

      if(checkCondition) {
        final products = (resData['products'] as List).map((product) => Product.fromJson(product)).toList();

        return GetProductsByCategorySuccess(products: products);
      }


      return GetProductsByCategoryFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi Get Product-By-Category:');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      final resData = e.response?.data;
      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message = resData['message'];
        return GetProductsByCategoryFailed(message: message);
      }else {
        return GetProductsByCategoryFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e,stackTrace) {
      print('Lỗi khi Get Product-By-Category:');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetProductsByCategoryFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<GetDetailProductResponse> getDetailProductRepository ({required String productId}) async {
    try{
      final res = await dio.get('/products/$productId');

      final resData = res.data;

      final checkCondition = res.statusCode == 200 && resData['product'] is Map<String,dynamic>;

      print('Resdata: $resData');

      print('Check condition: $checkCondition');
      if(checkCondition){
        final product = Product.fromJson(resData['product']);
        return GetDetailProductSuccess(product: product);
      }

      return GetDetailProductFailed(message: 'JSON trả về sai định dạng');
    }on DioException catch(e){
      final resData = e.response?.data;

      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message= resData['message'];
        return GetDetailProductFailed(message: message);
      }else {
        return GetDetailProductFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e,stackStrace) {
      print('Chi tiết lỗi: $e');
      print('Stacktrace: $stackStrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetDetailProductFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }


  Future<ProductReviewsResponse?> getProductReviewsRepository({
    required String productId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final res = await dio.get('/review', queryParameters: {
        'productId': productId,
        'page': page,
        'limit': limit,
      });

      final resData = res.data;

      print('Get Reviews - Status: ${res.statusCode}');
      print('Reviews Data: $resData');

      final checkCondition = res.statusCode == 200 && resData is Map<String, dynamic>;

      if (checkCondition) {
        final reviewsResponse = ProductReviewsResponse.fromMap(resData);
        return reviewsResponse;
      }

      return null;
    } on DioException catch (e) {
      print('Error getting reviews: $e');
      return null;
    } catch (e) {
      print('Error getting reviews: $e');
      return null;
    }
  }

}