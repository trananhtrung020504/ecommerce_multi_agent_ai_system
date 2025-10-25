

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/repository/wallet_repository.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/type_def/wallet_response.dart';

final WalletControllerProvider = Provider((ref) {
  final WalletRepository = ref.read(WalletRepositoryProvider);
  return WalletController(repo: WalletRepository);
});


final GetMyWalletFutureProvider = FutureProvider((ref) {
  final controller = ref.read(WalletControllerProvider);

  return controller.getMyWalletController();
});


class WalletController {
  final WalletRepository repo;

  WalletController({required this.repo});

  Future<GetMyWalletReponse> getMyWalletController () {
    return repo.getMyWalletRepository();
  }

  Future<CreateVNPAYPaymentSessionResponse> createVNPAYPaymentSessionController({required int amount, required String type}) {
    return repo.createVNPAYPaymentSessionRepository(amount: amount,type: type);
  }

  Future<CreateZALOPayPaymentSessionResponse> createZALOPayPaymentSessionController({required int amount, required String type}) {
    return repo.createZALOPayPaymentSessionRepository(amount: amount,type: type);
  }
}