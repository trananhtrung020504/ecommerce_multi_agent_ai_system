


import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/type_def/wallet_response.dart';
import 'package:laptrinhdidong/model/wallet/wallet_model.dart';

final WalletRepositoryProvider = Provider((ref) {
  final dio = ref.read(DioClientProvider);
  return WalletRepository(dio: dio);
});

class WalletRepository {
  final Dio dio;

  WalletRepository({required this.dio});


  Future<GetMyWalletReponse> getMyWalletRepository () async {
    try{
      final res = await dio.get('/wallet');

      final resData = res.data;

      print('Dữ liệu trả về khi lấy ví: $resData');

      final checkCondition = res.statusCode == 200 && resData is Map<String,dynamic> && resData['wallet'] is Map<String,dynamic>;

      print('Kiểm tra điều kiện: $checkCondition');

      if(checkCondition){
        final wallet = WalletModel.fromMap(resData['wallet']);

        return GetMyWalletSuccess(wallet: wallet);
      }

      return GetMyWalletFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Chi tiết lỗi khi lấy ví : $e');
      print('Lỗi  Dio');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetMyWalletFailed(message: 'Lỗi kết nối hoặc máy chủ');
    } catch (e,stackTrace){
      print('Chi tiết lỗi khi lấy ví : $e');
      print('Không phải lỗi Dio');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetMyWalletFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<CreateVNPAYPaymentSessionResponse> createVNPAYPaymentSessionRepository ({required int amount, required String type}) async {
    try{
      final res = await dio.post('/payment/vnpay/create',data: {
        "amount":amount,
        "orderInfo": {
          "type": type,
          "paymentMethod":"VNPAY",
          "amount":amount
        }
      });

      final resData = res.data;

      print('Dữ liệu trả về khi nạp tiền bằng VNPAY: $resData');

      final checkCondition = res.statusCode == 200 && resData is Map<String,dynamic> && resData['paymentUrl'] != null;

      print('Kiểm tra điều kiện: $checkCondition');

      if(checkCondition){
        final paymentUrl = resData['paymentUrl'];

        return CreateVNPAYPaymentSessionSuccess(paymentUrl: paymentUrl);
      }

      return CreateVNPAYPaymentSessionFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Chi tiết lỗi khi nạp tiền bằng VNPAY: $e');
      print('Lỗi  Dio');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return CreateVNPAYPaymentSessionFailed(message: 'Lỗi kết nối hoặc máy chủ');
    } catch (e,stackTrace){
      print('Chi tiết lỗi khi nạp tiền bằng VNPAY: $e');
      print('Không phải lỗi Dio');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return CreateVNPAYPaymentSessionFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

  Future<CreateZALOPayPaymentSessionResponse> createZALOPayPaymentSessionRepository ({required int amount, required String type}) async {
    try{
      final res = await dio.post('/payment/zalopay/create',data: {
        "amount":amount,
        "orderInfo": {
          "type": type,
          "paymentMethod":"ZALOPAY",
          "amount":amount
        },
        "type": type,
      });

      final resData = res.data;

      print('Dữ liệu trả về khi nạp tiền bằng ZALOPAY: $resData');

      final checkCondition = res.statusCode == 200 && resData is Map<String,dynamic> && resData['order_url'] != null && resData['zp_trans_token'] != null && resData['transactionCode'] != null;

      print('Kiểm tra điều kiện: $checkCondition');

      if(checkCondition){
        final orderUrl = resData['order_url'];
        final zpTransToken = resData['zp_trans_token'];
        final transactionCode = resData['transactionCode'];

        return CreateZALOPayPaymentSessionSuccess(
          orderUrl: orderUrl,
          zpTransToken: zpTransToken,
          transactionCode: transactionCode,
        );
      }

      return CreateZALOPayPaymentSessionFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Chi tiết lỗi khi nạp tiền bằng ZALOPAY: $e');
      print('Lỗi  Dio');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      print('Response Status Code: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');
      final errorMessage = e.response?.data?['message'] ?? 'Lỗi kết nối hoặc máy chủ';
      return CreateZALOPayPaymentSessionFailed(message: errorMessage);
    } catch (e,stackTrace){
      print('Chi tiết lỗi khi nạp tiền bằng ZALOPAY: $e');
      print('Không phải lỗi Dio');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return CreateZALOPayPaymentSessionFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }
}
