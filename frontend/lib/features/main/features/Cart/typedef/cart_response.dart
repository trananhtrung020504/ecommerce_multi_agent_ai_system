import 'package:laptrinhdidong/model/cart/cart_model.dart';
import 'package:laptrinhdidong/model/voucher/voucher_model.dart';

sealed class AddToCartResponse {}

class AddToCartSuccess extends AddToCartResponse{
  final String message;
  final int totalProducts;
  final List<CartItem> cartItems;

  AddToCartSuccess({required this.message,required this.totalProducts, required this.cartItems});
}

class AddToCartFailed extends AddToCartResponse{
  final String message;

  AddToCartFailed({required this.message});
}

sealed class GetCartResponse {}

class GetCartSuccess extends GetCartResponse {
  final List<CartItem> cartItems;
  GetCartSuccess({required this.cartItems});
}

class GetCartFailed extends GetCartResponse {
  final String message;
  GetCartFailed({required this.message});
}

sealed class UpdateCartResponse {}

class UpdateCartSuccess extends UpdateCartResponse{
  final List<CartItem> cartItems;

  UpdateCartSuccess({required this.cartItems});
}

class UpdateCartFailed extends UpdateCartResponse{
  final String message;
  final List<CartItem>? cartItems;
  UpdateCartFailed({required this.message, this.cartItems});
}


sealed class ApplyVoucherResponse {}

class ApplyVoucherSuccess extends ApplyVoucherResponse{
  final VoucherModel voucher;
  ApplyVoucherSuccess({required this.voucher});
}

class ApplyVoucherFailed extends ApplyVoucherResponse{
  final String message;

  ApplyVoucherFailed({required this.message});
}
