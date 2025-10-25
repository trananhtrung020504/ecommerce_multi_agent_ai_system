import 'package:laptrinhdidong/model/transaction_wallet/transaction_wallet_model.dart';

sealed class GetTransactionWalletResponse {}

class GetTransactionWalletSuccess extends GetTransactionWalletResponse{
  final TransactionWalletModel transactions;

  GetTransactionWalletSuccess({required this.transactions});
}


class GetTransactionWalletFailed extends GetTransactionWalletResponse{
  final String message;

  GetTransactionWalletFailed({required this.message});
}