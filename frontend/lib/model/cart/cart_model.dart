import 'package:laptrinhdidong/model/product/product_model.dart';
import 'package:laptrinhdidong/model/shipping/shipping_model.dart';
import 'package:laptrinhdidong/model/voucher/voucher_model.dart';

class CartItem {
  final Product product;
  final int quantity;

  CartItem({required this.quantity, required this.product});

  CartItem copyWith({Product? product, int? quantity}) {
    return CartItem(
      quantity: quantity ?? this.quantity,
      product: product ?? this.product,
    );
  }
}

class CartModel {


  final List<CartItem> cartItems;
  final int beforePrice;
  final int afterPrice;
  final int discountPrice;
  final VoucherModel? voucher;
  final ShippingModel? shipping;
  CartModel({required this.cartItems,required this.afterPrice, this.shipping,required this.beforePrice, required this.discountPrice, this.voucher});

  CartModel copyWith({List<CartItem>? cartItems, int? afterPrice, int? beforePrice , ShippingModel? shipping, int? discountPrice, VoucherModel? voucher}) {
    return CartModel(
      cartItems: cartItems ?? this.cartItems,
      shipping: shipping ?? this.shipping,
      beforePrice: beforePrice ?? this.beforePrice,
      afterPrice: afterPrice ?? this.afterPrice,
      discountPrice: discountPrice ?? this.discountPrice,
      voucher: voucher ?? this.voucher
    );
  }
}





class CartQuantity {
  final int totalProducts;

  CartQuantity({required this.totalProducts});

  CartQuantity copyWith({int? totalProducts}){
    return CartQuantity(totalProducts: totalProducts ?? this.totalProducts);
  }
}
