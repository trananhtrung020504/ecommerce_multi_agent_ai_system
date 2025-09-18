import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller.dart';

class CartQuantityState {
  final int totalProducts;

  CartQuantityState({required this.totalProducts});

  CartQuantityState copyWith ({int? totalProducts}){
    return CartQuantityState(totalProducts: totalProducts ?? this.totalProducts);
  }
}

class CartQuantityAsyncNotifier extends AsyncNotifier<CartQuantityState>{
  @override
  FutureOr<CartQuantityState> build() async {
    final result = await ref.read(CartControllerProvider).GetCartQuantityController();

    return CartQuantityState(totalProducts: result);
  }


  void updateCartQuantityState({required int totalProducts}) {
    final currentState = state.value;

    if(currentState == null) return;

    state = AsyncData(currentState.copyWith(totalProducts: totalProducts));
  }
}

final CartQuantityAsyncNotifierProvider = AsyncNotifierProvider<CartQuantityAsyncNotifier,CartQuantityState>(CartQuantityAsyncNotifier.new);