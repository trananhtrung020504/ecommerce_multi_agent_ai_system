

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/controller/wallet_controller.dart';
import 'package:laptrinhdidong/features/main/features/Wallet/type_def/wallet_response.dart';
import 'package:laptrinhdidong/model/wallet/wallet_model.dart';

class WalletState {
  final WalletModel wallet;

  WalletState({required this.wallet});

  WalletState copyWith({
    WalletModel? wallet
}){
    return WalletState(wallet: wallet ?? this.wallet);
  }
}

class WalletControllerAsyncNotifier extends AsyncNotifier<WalletState>{
  @override
  FutureOr<WalletState> build() async {
    final result = await ref.read(WalletControllerProvider).getMyWalletController();

    if(result is GetMyWalletSuccess){
      return WalletState(wallet: result.wallet);
    }

    return WalletState(wallet: WalletModel(walletId: 'Lỗi Wallet', money: 0));
  }

  void updateWallet(int balanceAfter){
    final currentState = state.value;

    if(currentState == null) return;

    final updatedWallet = WalletModel(walletId: currentState.wallet.walletId, money: balanceAfter);
    state = AsyncData(currentState.copyWith(wallet: updatedWallet));
  }
}

final WalletControllerAsyncNotifierProvider = AsyncNotifierProvider<WalletControllerAsyncNotifier,WalletState>(WalletControllerAsyncNotifier.new);