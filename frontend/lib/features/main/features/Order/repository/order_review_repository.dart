import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/Order/typedef/order_review_response.dart';
import 'package:laptrinhdidong/model/order/order_review_model.dart';

final OrderReviewRepositoryProvider = Provider((ref) {
  final dio = ref.read(DioClientProvider);
  return OrderReviewRepository(dio: dio);
});

class OrderReviewRepository {
  final Dio dio;

  OrderReviewRepository({required this.dio});


  Future<GetOrdersForReviewResponse> getOrdersForReview() async {
    try {
      final res = await dio.get('/order/review?isReview=false');

      final resData = res.data;

      print('getOrdersForReview - Repository: Data -> $resData');

      final checkCondition = res.statusCode == 200 && resData['orders'] is List;

      if (checkCondition) {
        final orderForReviewModel = OrderForReviewModel.fromMap(resData);
        return GetOrdersForReviewSuccess(orderForReview: orderForReviewModel);
      }

      return GetOrdersForReviewFailed(
          message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('Lỗi khi getOrdersForReview - Repository');
      print('Lỗi ở DIO: $e');
      print('StackTrace: $stackTrace');

      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return GetOrdersForReviewFailed(message: resData['message']);
      }

      return GetOrdersForReviewFailed(message: 'Lỗi kết nối hoặc máy chủ');
    } catch (e, stackTrace) {
      print('Lỗi khi getOrdersForReview - Repository');
      print('Không phải lỗi DIO: $e');
      print('StackTrace: $stackTrace');
      return GetOrdersForReviewFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }


  Future<GetOrdersForReviewResponse> getReviewedOrders() async {
    try {
      final res = await dio.get('/order/review?isReview=true');

      final resData = res.data;

      print('getReviewedOrders - Repository: Data -> $resData');

      final checkCondition = res.statusCode == 200 && resData['orders'] is List;

      if (checkCondition) {
        final orderForReviewModel = OrderForReviewModel.fromMap(resData);
        return GetOrdersForReviewSuccess(orderForReview: orderForReviewModel);
      }

      return GetOrdersForReviewFailed(
          message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('Lỗi khi getReviewedOrders - Repository');
      print('Lỗi ở DIO: $e');
      print('StackTrace: $stackTrace');

      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return GetOrdersForReviewFailed(message: resData['message']);
      }

      return GetOrdersForReviewFailed(message: 'Lỗi kết nối hoặc máy chủ');
    } catch (e, stackTrace) {
      print('Lỗi khi getReviewedOrders - Repository');
      print('Không phải lỗi DIO: $e');
      print('StackTrace: $stackTrace');
      return GetOrdersForReviewFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }


  Future<SubmitReviewResponse> submitReview({
    required String productId,
    required String orderId,
    required int rating,
    required String title,
    required String comment,
  }) async {
    try {
      print('\n SUBMIT REVIEW REQUEST');
      print('Calling: POST /review');
      print('Body: {productId: $productId, orderId: $orderId, rating: $rating, title: $title, comment: $comment}');

      final res = await dio.post('/review', data: {
        'productId': productId,
        'orderId': orderId,
        'rating': rating,
        'title': title,
        'comment': comment,
      });

      final resData = res.data;

      print(' SUBMIT REVIEW RESPONSE');
      print('Status Code: ${res.statusCode}');
      print('Data: $resData');

      final checkCondition = res.statusCode == 200 && resData['message'] != null;

      if (checkCondition) {
        print('SubmitReviewSuccess: ${resData['message']}');
        return SubmitReviewSuccess(message: resData['message']);
      }

      print('SubmitReviewFailed: Wrong response format');
      return SubmitReviewFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('SUBMIT REVIEW ERROR (DioException)');
      print('Error: $e');
      print('Status Code: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');
      print('StackTrace: $stackTrace');

      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return SubmitReviewFailed(message: resData['message']);
      }

      return SubmitReviewFailed(message: 'Lỗi kết nối hoặc máy chủ');
    } catch (e, stackTrace) {
      print('SUBMIT REVIEW ERROR (Generic)');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      return SubmitReviewFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }


  Future<CancelOrderResponse> cancelOrder({required String orderId}) async {
    try {
      final res = await dio.put('/order/cancel/$orderId');

      final resData = res.data;

      print('cancelOrder - Repository: Data -> $resData');

      final checkCondition = res.statusCode == 200 && resData['message'] != null;

      if (checkCondition) {
        return CancelOrderSuccess(message: resData['message']);
      }

      return CancelOrderFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e, stackTrace) {
      print('Lỗi khi cancelOrder - Repository');
      print('Lỗi ở DIO: $e');
      print('StackTrace: $stackTrace');

      final resData = e.response?.data;
      if (resData is Map<String, dynamic> && resData['message'] != null) {
        return CancelOrderFailed(message: resData['message']);
      }

      return CancelOrderFailed(message: 'Lỗi kết nối hoặc máy chủ');
    } catch (e, stackTrace) {
      print('Lỗi khi cancelOrder - Repository');
      print('Không phải lỗi DIO: $e');
      print('StackTrace: $stackTrace');
      return CancelOrderFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }
}
