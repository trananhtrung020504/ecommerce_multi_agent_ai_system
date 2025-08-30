import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/Search/typedef/search_response.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';

final SearchRepositoryProvider = Provider<SearchRepository>((ref) {
  final dio = ref.read(DioClientProvider);
  return SearchRepository(dio: dio);
});

class SearchRepository {
  final Dio dio;

  SearchRepository({required this.dio});



  Future<SearchResponse> searchProductsRepository({
    required String query,
    int page = 1,
    int limit = 8,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return SearchEmpty();
      }

      final res = await dio.get(
        '/products/search',
        queryParameters: {
          'query': query,
          'pages': page,
          'limit': limit,
        },
      );

      print('Search Response status: ${res.statusCode}');
      print('Search Response data type: ${res.data.runtimeType}');
      print('Search Response data: ${res.data}');

      final resData = res.data as Map<String, dynamic>;


      if (res.statusCode == 200 &&
          resData['success'] == true &&
          resData['data'] != null) {

        final data = resData['data'] as Map<String, dynamic>;


        final productsList = data['products'];
        if (productsList == null || productsList is! List) {
          print('Products field is null or not a list');
          return SearchFailed(message: 'Dữ liệu trả về sai định dạng');
        }

        final products = (productsList as List)
            .map((product) {
              try {
                print('Product item type: ${product.runtimeType}');
                if (product is! Map<String, dynamic>) {
                  print('Product is not a Map, skipping: $product');
                  return null;
                }

                final productMap = product as Map<String, dynamic>;


                print('Product fields: _id=${productMap['_id']}, name=${productMap['name']}, price=${productMap['price']}, media count=${(productMap['media'] is List) ? (productMap['media'] as List).length : 0}');


                final safeProduct = {
                  ...productMap,
                  'gender': productMap['gender'] ?? 'unknown',
                  'size': productMap['size'] ?? 'unknown',
                  'viewCount': productMap['viewCount'] ?? 0,
                  'stock': productMap['stock'] ?? 0,
                  'categories': productMap['categories'] ?? [],
                  'averageScore': productMap['averageScore'] ?? 0,
                  'description': productMap['description'] ?? [],
                };

                print('Parsed product safely: ${safeProduct['name']}');
                return Product.fromJson(safeProduct);
              } catch (e, st) {
                print('! Error parsing product: $e');
                print('! StackTrace: $st');
                print('! Failed product data: $product');
                return null;
              }
            })
            .whereType<Product>()
            .toList();

        print('Successfully parsed ${products.length} products');

        return SearchSuccess(
          products: products,
          totalPages: (data['totalPages'] as num?)?.toInt() ?? 1,
          totalDocuments: (data['totalDocuments'] as num?)?.toInt() ?? 0,
          currentPage: (data['currentPage'] as num?)?.toInt() ?? 1,
        );
      }

      return SearchFailed(
        message: resData['message'] ?? 'Tìm kiếm thất bại',
      );
    } on DioException catch (e) {
      print('Dio error in search: ${e.message}');
      print('Dio error type: ${e.type}');
      print('Dio error response: ${e.response?.data}');
      return SearchFailed(
        message: e.message ?? 'Lỗi kết nối',
      );
    } catch (e, st) {
      print('Unexpected error in search: $e');
      print('StackTrace: $st');
      return SearchFailed(
        message: 'Đã xảy ra lỗi: $e',
      );
    }
  }
}
