import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/Order/typedef/order_response.dart';
import 'package:laptrinhdidong/model/order/order_model.dart';
import 'package:laptrinhdidong/model/shipping/shipping_model.dart';

final OrderRepositoryProvider = Provider((ref) {
  final dio = ref.read(DioClientProvider);
  return OrderRepository(dio: dio);
});

class OrderRepository {
  final Dio dio;

 OrderRepository({required this.dio});
  Future<GetOrderByStatusResponse> getOrderByStatus ({required String status}) async {
    try{
      final res = await dio.get('/order/status',data: {
        'status':status
      });

      final resData = res.data;

      print('Get Order By Status ở Order-Repository: Data ->  $resData');

      final checkCondition = res.statusCode == 200 && resData['orders'] is List;

      if(checkCondition) {
        final ordersRaw = resData['orders'] as List;
        final orderModels = ordersRaw.map((order) => OrderModel.fromMap(order)).toList();
        return GetOrderByStatusSuccess(orders: orderModels);
      }


      return GetOrderByStatusFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi Get Order By Status ở Order-Repository');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetOrderByStatusFailed(message: 'Lỗi kết nối hoặc máy chủ');

    } catch (e,stackTrace) {
      print('Lỗi khi Get Order By Status ở Order-Repository');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetOrderByStatusFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<CreateOrderResponse> createOrderRepository ({required String shippingId, String? voucher, required List<Map<String,dynamic>> orderItems}) async {
    try{
      final res = await dio.post('/order',data: {
        "orderItems": orderItems,
        "shippingId" : shippingId,
        "voucher" : voucher?.toUpperCase()
      });

      final resData = res.data;

      print('Create-Order ở Order-Repository: Data ->  $resData');

      final checkCondition = res.statusCode == 201 && resData['message'] != null;

      if(checkCondition) {
        final message = resData['message'];
        return CreateOrderSuccess(message: message);
      }


      return CreateOrderSuccess(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi Create-Order ở Order-Repository');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      final resData = e.response?.data;

      if(resData is Map<String,dynamic> && resData['message'] != null){
        final message = resData['message'];
        return CreateOrderFailed(message: message);
      }
      return CreateOrderFailed(message: 'Lỗi kết nối hoặc máy chủ');

    } catch (e,stackTrace) {
      print('Lỗi khi Create-Order ở Order-Repository');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return CreateOrderFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<GetShippingMethodReponse> getShippingMethodRepository () async {
    try{
      final res = await dio.get('/shipping-method');

      final resData = res.data;

      print('Get Shipping Method ở Order-Repository: Data ->  $resData');

      final checkCondition = res.statusCode == 200 && resData['shippingMethods'] is List;

      if(checkCondition) {
        final shipping = (resData['shippingMethods'] as List).map((shipping) => ShippingModel.fromMap(shipping)).toList();

        return GetShippingMethodSuccess(shipMethods: shipping);
      }


      return GetShippingMethodFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi lấy Shipping-Method ở Order-Repository');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetShippingMethodFailed(message: 'Lỗi kết nối hoặc máy chủ');

    } catch (e,stackTrace) {
      print('Lỗi khi lấy Shipping-Method ở Order-Repository');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetShippingMethodFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

}