


import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/features/main/features/Cart/repository/cart_repository.dart';
import 'package:laptrinhdidong/features/main/features/Cart/typedef/cart_response.dart';

final CartControllerProvider = Provider((ref) {
  final repo = ref.read(CartRepositoryProvider);

  return CartController(repo: repo);
});

final GetCartFutureProvider = FutureProvider((ref) {
  final controller = ref.read(CartControllerProvider);
  return controller.GetCartController();
});

final GetCartQuantityFutureProvider = FutureProvider((ref) {
  final controller = ref.read(CartControllerProvider);
  return controller.GetCartQuantityController();
});

class CartController {
  final CartRepository repo;

  CartController({required this.repo});


  Future<GetCartResponse> GetCartController () async {
    return repo.GetCartRepostiory();
  }

  Future<AddToCartResponse> AddToCartController({required String productId, required int quantity}) {
    return repo.AddToCartRepository(productId: productId, quantity: quantity);
  }

  Future<ApplyVoucherResponse> ApplyVoucherController({required String voucherCode}) {
    return repo.ApplyVoucherRepository(voucherCode: voucherCode);
  }

  Future<UpdateCartResponse> UpdateCartController({required String productId,required int quantity}){
    return repo.UpdateCartRepository(productId: productId, quantity: quantity);
  }

  Future<int> GetCartQuantityController() {
    return repo.GetCartQuantityRepository();
  }
}
