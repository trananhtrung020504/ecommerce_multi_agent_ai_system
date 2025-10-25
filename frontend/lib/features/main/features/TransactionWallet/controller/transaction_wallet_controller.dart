

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/repository/transaction_wallet_repository.dart';
import 'package:laptrinhdidong/features/main/features/TransactionWallet/typedef/transaction_wallet_response.dart';


final TransactionWalletControllerProvider = Provider((ref) {
  final repo = ref.read(TransactionWalletRepositoryProvider);
  return TransactionWalletController(repo: repo);
});


final GetTransactionFutureProvider = FutureProvider((ref) {
  final controller = ref.read(TransactionWalletControllerProvider);
  return controller.getTransactionWalletRepository();
});

class TransactionWalletController {
  final TransactionWalletRepository repo;

  TransactionWalletController({required this.repo});


  Future<GetTransactionWalletResponse> getTransactionWalletRepository(){
    return repo.getTransactionRepository();
  }
}