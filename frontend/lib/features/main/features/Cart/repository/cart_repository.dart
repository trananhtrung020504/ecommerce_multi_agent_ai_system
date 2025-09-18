import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/Cart/typedef/cart_response.dart';
import 'package:laptrinhdidong/model/cart/cart_model.dart';
import 'package:laptrinhdidong/model/product/product_model.dart';
import 'package:laptrinhdidong/model/voucher/voucher_model.dart';

final CartRepositoryProvider = Provider((ref) {
  final dioClient = ref.read(DioClientProvider);
  return CartRepository(dio: dioClient);
});

class CartRepository {
  final Dio dio;

  CartRepository({required this.dio});

  Future<AddToCartResponse> AddToCartRepository({
    required String productId,
    required int quantity,
  }) async {
    try {
      final res = await dio.post(
        '/cart',
        data: {"productId": productId, "quantity": quantity},
      );

      final resData = res.data;

      print('Dữ liệu trả về khi thêm sản phẩm vào giỏ hàng: $resData');

      final checkCondition =
          res.statusCode == 200 &&
          resData['message'] != null &&
          resData['cartNew'] is Map<String, dynamic> &&
          resData['cartNew']['_id'] != null && resData['cartNew']['totalProducts'] != null &&
          resData['cartNew']['products'] is List;

      print('Check condition: $checkCondition');

      if (checkCondition) {
        final message = resData['message'];
        final totalProducts = resData['cartNew']['totalProducts'];
        final cartItems = (resData['cartNew']['products'] as List).map((p) => CartItem(quantity: p['quantity'], product: Product.fromJson(p['productId']))).toList();
        return AddToCartSuccess(message: message,totalProducts: totalProducts,cartItems: cartItems);
      }

      return AddToCartFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('Chi tiết lỗi khi thêm sản phẩm vào giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return AddToCartFailed(message: resData['message']);
      } else {
        return AddToCartFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackTrace) {
      print('Chi tiết lỗi khi thêm sản phẩm vào giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      return AddToCartFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<GetCartResponse> GetCartRepostiory() async {
    try {
      final res = await dio.get('/cart');

      final resData = res.data;

      print('Dữ liệu trả về khi lấy sản phẩm trong giỏ hàng: $resData');

      final checkCondition =
          res.statusCode == 200 &&
          resData['cart'] is Map<String, dynamic> &&
          resData['cart']['_id'] != null &&
          resData['cart']['products'] is List;

      print('Check condition: $checkCondition');

      if (checkCondition) {
        final products = (resData['cart']['products'] as List)
            .map((c) => Product.fromJson(c['productId']))
            .toList();
        final List<CartItem> cartItemList = [];

        for (int i = 0; i < products.length; i++) {
          final quantity = resData['cart']['products'][i]['quantity'];
          final product = Product.fromJson(
            resData['cart']['products'][i]['productId'],
          );
          cartItemList.add(CartItem(quantity: quantity, product: product));
        }
        return GetCartSuccess(cartItems: cartItemList);
      }

      return GetCartFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('Chi tiết lỗi khi thêm sản phẩm vào giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return GetCartFailed(message: resData['message']);
      } else {
        return GetCartFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackTrace) {
      print('Chi tiết lỗi khi lấy giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      return GetCartFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<ApplyVoucherResponse> ApplyVoucherRepository({
    required String voucherCode,
  }) async {
    try {
      final res = await dio.get(
        '/voucher/apply',
        data: {"voucherCode": voucherCode},
      );

      final resData = res.data;

      print('Dữ liệu trả về khi nhập mã giảm giá vào giỏ hàng: $resData');

      final checkCondition =
          res.statusCode == 200 &&
          resData is Map<String, dynamic> &&
          resData['message'] != null &&
          resData['voucher'] is Map<String, dynamic>;

      print('Check condition Apply-Voucher: $checkCondition');

      if (checkCondition) {
        final message = resData['message'];
        final voucher = VoucherModel.fromMap(resData['voucher']);
        return ApplyVoucherSuccess(voucher: voucher);
      }

      return ApplyVoucherFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('Chi tiết lỗi khi nhập mã giảm giá vào giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return ApplyVoucherFailed(message: resData['message']);
      } else {
        return ApplyVoucherFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackTrace) {
      print('Chi tiết lỗi khi nhập mã giảm giá vào giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      return ApplyVoucherFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<UpdateCartResponse> UpdateCartRepository({
    required String productId,
    required int quantity,
  }) async {
    try {
      final res = await dio.put(
        '/cart',
        data: {"productId": productId, "quantity": quantity},
      );

      final resData = res.data;

      print('Dữ liệu trả về khi cập nhật giỏ hàng: $resData');

      final checkCondition =
          res.statusCode == 200 &&
          resData['cartNew'] is Map<String, dynamic> &&
          resData['cartNew']['products'] is List;

      print('Check condition: $checkCondition');

      if (checkCondition) {
        final cartItems = (resData['cartNew']['products'] as List)
            .map(
              (p) => CartItem(
                quantity: p['quantity'],
                product: Product.fromJson(p['productId']),
              ),
            )
            .toList();
        return UpdateCartSuccess(cartItems: cartItems);
      }

      return UpdateCartFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('Chi tiết lỗi khi cập nhật giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        final cartItems =resData['cartNew']['products'] is List ? (resData['cartNew']['products'] as List)
            .map(
              (p) => CartItem(
                quantity: p['quantity'],
                product: Product.fromJson(p['productId']),
              ),
            )
            .toList() : [] as List<CartItem>;
        return UpdateCartFailed(message: resData['message'],cartItems: cartItems);
      } else {
        return UpdateCartFailed(message: 'Lỗi kết nối hoặc máy chủ');
      }
    } catch (e, stackTrace) {
      print('Chi tiết lỗi khi cập nhật giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      return UpdateCartFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<int> GetCartQuantityRepository() async {
    try {
      final res = await dio.get(
        '/cart/quantity',

      );

      final resData = res.data;

      print('Dữ liệu trả về khi lấy số lượng sản phẩm trong giỏ hàng: $resData');

      final checkCondition =
          res.statusCode == 200 && resData['cart']['totalProducts'] != null;

      print('Check condition: $checkCondition');

      if (checkCondition) {
        final totalProducts = resData['cart']['totalProducts'] as int;
        return totalProducts;
      }

      return 0;
    } on DioException catch (e, stackTrace) {
      print('Chi tiết lỗi khi lấy số lượng sản phẩm trong giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      return 0;
    } catch (e, stackTrace) {
      print('Chi tiết lỗi khi lấy số lượng sản phẩm trong giỏ hàng: $e');
      print('RuntimeType: ${e.runtimeType}');
      print('StackStrace: $stackTrace');
      return 0;
    }
  }
}
