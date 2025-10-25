



import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/network/dio_client.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/typedef/transaction_wallet_response.dart';
import 'package:laptrinhdidong/model/transaction_wallet/transaction_wallet_model.dart';

final TransactionWalletRepositoryProvider = Provider((ref) {
  final dioClient = ref.read(DioClientProvider);

  return TransactionWalletRepository(dio: dioClient);
});

class TransactionWalletRepository {
  final Dio dio;

  TransactionWalletRepository({required this.dio});


  Future<GetTransactionWalletResponse> getTransactionRepository () async {
    try{
      final res = await dio.get('/transaction-wallet');

      final resData = res.data;

      print('Get Transaction-Wallet: Data ->  $resData');

      final checkCondition = res.statusCode == 200 && resData['transactionsWallet'] is List;

      if(checkCondition) {

        /*
          [
            { "_id": 1 , list: [ {id: 'A'}, {id: 'B'} ] },
            { "_id": 2 , list: [ {id: 'C'}, {id: 'D'} ] },

            .expand đi vào từng object
            -> Lần 1 đi vào object A , mở khoá List lấy ra phần tử ( {id:'A'} , {id:'B'} , ...)
            -> Đang là iterable nên tiếp tục sử dụng map -> .map trả về iterable TransactionWalletItem,
            -> .toList để biến thành 1 List
          ]
         */










        final transactionsRaw = resData['transactionsWallet'] as List;


        final transactionGroups = transactionsRaw.map((group) {
          final date = TransactionGroupDate.fromMap(group['_id']);
          final transactionItems = (group['list'] as List).map((transactionItemRaw) => TransactionWalletItem.fromMap(transactionItemRaw)).toList();

          return TransactionWalletGroup.fromData(date, transactionItems);
        }).toList();


        final transactionModel = TransactionWalletModel.fromData(transactionGroups);
        return GetTransactionWalletSuccess(transactions: transactionModel);
      }


      return GetTransactionWalletFailed(message: 'Dữ liệu trả về sai định dạng');
    } on DioException catch (e,stackTrace) {
      print('Lỗi khi Get Transaction-Wallet');
      print('Lỗi ở DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetTransactionWalletFailed(message: 'Lỗi kết nối hoặc máy chủ');

    } catch (e,stackTrace) {
      print('Lỗi khi Get Transaction-Wallet');
      print('Không phải lỗi DIO');
      print('Chi tiết lỗi: $e');
      print('StackTrace: $stackTrace');
      print('RuntimeType: ${e.runtimeType}');
      return GetTransactionWalletFailed(message: 'Đã có lỗi không mong muốn xảy ra');
    }
  }

}