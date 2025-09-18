import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/common/utils/handle.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_controller.dart';
import 'package:laptrinhdidong/features/main/features/Cart/controller/cart_quantity_async_notifier.dart';
import 'package:laptrinhdidong/features/main/features/Cart/typedef/cart_response.dart';
import 'package:laptrinhdidong/model/cart/cart_model.dart';
import 'package:laptrinhdidong/model/shipping/shipping_model.dart';

class CartState {
  final CartModel cart;
  final bool isUpdatingCart;

  CartState({required this.cart, required this.isUpdatingCart});

  CartState copyWith({CartModel? cart, bool? isUpdatingCart}) {
    return CartState(
      cart: cart ?? this.cart,
      isUpdatingCart: isUpdatingCart ?? this.isUpdatingCart,
    );
  }
}

class CartStateAsyncNotifier extends AsyncNotifier<CartState> {
  Timer? _increaseTimer;
  Timer? _decreaseTimer;

  @override
  FutureOr<CartState> build() async {
    final result = await ref.read(CartControllerProvider).GetCartController();

    if (result is GetCartSuccess) {
      final cartItems = result.cartItems;
      final int beforePrice = cartItems.fold(
        0,
        (sum, cart) => sum + cart.quantity * cart.product.price,
      );
      final int afterPrice = beforePrice;
      final int discountPrice = 0;
      return CartState(
        cart: CartModel(
          cartItems: cartItems,
          beforePrice: beforePrice,
          afterPrice: afterPrice,
          discountPrice: discountPrice,
        ),
        isUpdatingCart: false,
      );
    }

    return CartState(
      cart: CartModel(
        cartItems: [],
        beforePrice: 0,
        afterPrice: 0,
        discountPrice: 0,
      ),
      isUpdatingCart: false,
    );
  }

  Future<void> addToCart({
    required String productId,
    required BuildContext context,
  }) async {
    final currentState = state.value;

    if (currentState == null)  return;

    final result = await ref
        .read(CartControllerProvider)
        .AddToCartController(productId: productId, quantity: 1);

    if (result is AddToCartSuccess) {
      final cartItemsList = result.cartItems;
      final newBeforePrice = cartItemsList.fold(
        0,
        (sum, cart) => sum + cart.quantity * cart.product.price,
      );
      final cart = currentState.cart;
      final shipping = cart.shipping;
      final voucher = cart.voucher;
      final discountPrice = voucher != null
          ? ((newBeforePrice + (shipping != null ? shipping.price : 0)) *
                    voucher.discountPercent /
                    100)
                .toInt()
          : 0;
      final afterPrice =
          newBeforePrice +
          (shipping != null ? shipping.price : 0) -
          discountPrice;

      state = AsyncData(
        CartState(
          cart: CartModel(
            cartItems: cartItemsList,
            afterPrice: afterPrice,
            beforePrice: newBeforePrice,
            discountPrice: discountPrice,
          ),
          isUpdatingCart: false,
        ),
      );

      ref.read(CartQuantityAsyncNotifierProvider.notifier).updateCartQuantityState(totalProducts: result.totalProducts);

      return ;
    } else if (result is AddToCartFailed) {
      final message = result.message;
      showSnackbarCustom(context: context, text: message);
      return;
    }
  }

  Future<void> UpdateCart({
    required String productId,
    required int quantity,
    required BuildContext context,
  }) async {
    final currentState = state.value;

    if (currentState == null) return;

    state = AsyncData(currentState.copyWith(isUpdatingCart: true));

    final result = await ref
        .read(CartControllerProvider)
        .UpdateCartController(productId: productId, quantity: quantity);

    final cart = currentState.cart;
    final shipping = cart.shipping;
    final shippingPrice = shipping != null ? shipping.price : 0;

    if (result is UpdateCartSuccess) {
      final newCartItems = result.cartItems;

      final newBeforePrice = newCartItems.fold(
        0,
        (sum, cart) => sum + cart.quantity * cart.product.price,
      );

      final voucher = cart.voucher;
      final newDiscount = voucher != null
          ? ((newBeforePrice + shippingPrice) * voucher.discountPercent / 100)
                .toInt()
          : 0;
      final afterPrice = newBeforePrice + shippingPrice - newDiscount;

      state = AsyncData(
        CartState(
          cart: CartModel(
            cartItems: newCartItems,
            afterPrice: afterPrice,
            shipping: shipping,
            beforePrice: newBeforePrice,
            discountPrice: newDiscount,
            voucher: voucher,
          ),
          isUpdatingCart: false,
        ),
      );
    } else if (result is UpdateCartFailed) {
      final message = result.message;
      final cartItems = result.cartItems;
      if (cartItems != null && cartItems.isNotEmpty) {
        final beforePrice = cartItems.fold(
          0,
          (sum, cart) => cart.quantity * cart.product.price,
        );

        final voucher = currentState.cart.voucher;
        final discountPrice = voucher != null
            ? ((beforePrice + shippingPrice) * voucher.discountPercent / 100)
                  .toInt()
            : 0;
        final afterPrice = ((beforePrice + shippingPrice) - discountPrice);
        state = AsyncData(
          CartState(
            cart: CartModel(
              cartItems: cartItems,
              afterPrice: afterPrice,
              shipping: shipping,
              beforePrice: beforePrice,
              discountPrice: discountPrice,
            ),
            isUpdatingCart: false,
          ),
        );
      }
      showSnackbarCustom(context: context, text: message);
    }
  }

  Future<void> applyVoucher({
    required String code,
    required BuildContext context,
  }) async {
    final currentState = state.value;

    if (currentState == null) return;

    final result = await ref
        .read(CartControllerProvider)
        .ApplyVoucherController(voucherCode: code);

    if (result is ApplyVoucherFailed) {
      final message = result.message;

      final shipping = currentState.cart.shipping;
      final int beforePrice = currentState.cart.cartItems.fold(
        0,
        (sum, cart) => sum + cart.quantity * cart.product.price,
      );
      final int afterPrice = shipping != null
          ? beforePrice + shipping.price
          : beforePrice;
      final int discountPrice = 0;
      state = AsyncData(
        CartState(
          cart: CartModel(
            cartItems: currentState.cart.cartItems,
            beforePrice: beforePrice,
            afterPrice: afterPrice,
            discountPrice: discountPrice,
            shipping: shipping,
            voucher: null,
          ),
          isUpdatingCart: false,
        ),
      );
      return showSnackbarCustom(context: context, text: message);
    } else if (result is ApplyVoucherSuccess) {
      final voucher = result.voucher;
      final cart = currentState.cart;
      final shipping = cart.shipping;
      final shippingPrice = shipping != null ? shipping.price : 0;
      final int discountPrice =
          ((cart.beforePrice + shippingPrice) * voucher.discountPercent / 100)
              .toInt();
      final int afterPrice =
          (cart.beforePrice +
                  shippingPrice -
                  ((cart.beforePrice + shippingPrice) *
                      voucher.discountPercent /
                      100))
              .toInt();
      state = AsyncData(
        CartState(
          cart: CartModel(
            cartItems: cart.cartItems,
            beforePrice: cart.beforePrice,
            shipping: shipping,
            afterPrice: afterPrice,
            discountPrice: discountPrice,
            voucher: voucher,
          ),
          isUpdatingCart: false,
        ),
      );
    }
  }

  void increaseLocalQuantity(String productId, BuildContext context) async {
    final currentState = state.value;

    if (currentState == null) return;

    if (currentState.isUpdatingCart) return;
    final updatedCartItems = currentState.cart.cartItems.map((cartItem) {
      if (cartItem.product.productId == productId) {
        return CartItem(
          quantity: cartItem.quantity + 1,
          product: cartItem.product,
        );
      }
      return cartItem;
    }).toList();

    state = AsyncData(
      currentState.copyWith(
        cart: currentState.cart.copyWith(cartItems: updatedCartItems),
      ),
    );
    _increaseTimer?.cancel();
    _decreaseTimer?.cancel();
    _increaseTimer = Timer(const Duration(milliseconds: 500), () async {
      final newCurrentState = state.value;
      if (newCurrentState == null) return;
      final item = newCurrentState.cart.cartItems.firstWhere(
        (e) => e.product.productId == productId,
      );

      await UpdateCart(
        productId: productId,
        quantity: item.quantity,
        context: context,
      );
    });
  }

  void decreaseLocalQuantity(String productId, BuildContext context) async {
    final currentState = state.value;

    if (currentState == null) return;

    if (currentState.isUpdatingCart) return;

    final updatedCartItems = currentState.cart.cartItems.map((cartItem) {
      if (cartItem.product.productId == productId) {
        return CartItem(
          quantity: cartItem.quantity - 1,
          product: cartItem.product,
        );
      }
      return cartItem;
    }).toList();

    state = AsyncData(
      currentState.copyWith(
        cart: currentState.cart.copyWith(cartItems: updatedCartItems),
      ),
    );
    _decreaseTimer?.cancel();
    _increaseTimer?.cancel();
    _decreaseTimer = Timer(const Duration(milliseconds: 500), () async {
      final newCurrentState = state.value;
      if (newCurrentState == null) return;
      final item = newCurrentState.cart.cartItems.firstWhere(
        (e) => e.product.productId == productId,
      );

      await UpdateCart(
        productId: productId,
        quantity: item.quantity,
        context: context,
      );
    });
  }

  void updateShipping(ShippingModel shipping) {
    final currentState = state.value;

    if (currentState == null) return;

    final cart = currentState.cart;
    final voucher = cart.voucher;
    final beforePrice = currentState.cart.beforePrice;
    final discountPrice = voucher != null
        ? ((beforePrice + shipping.price) * voucher.discountPercent / 100)
              .toInt()
        : 0;
    final afterPrice = beforePrice + shipping.price - discountPrice;

    state = AsyncData(
      CartState(
        cart: currentState.cart.copyWith(
          discountPrice: discountPrice,
          afterPrice: afterPrice,
          shipping: shipping,
        ),
        isUpdatingCart: false,
      ),
    );
  }



  void restartShippingAndVoucher() {
    final currentState = state.value;

    if (currentState == null) return;

    final beforePrice = currentState.cart.beforePrice;
    final discountPrice = 0;
    final voucher = null;
    final shipping = null;
    final afterPrice = beforePrice;

    state = AsyncData(
      currentState.copyWith(
        isUpdatingCart: false,
        cart: currentState.cart.copyWith(
          beforePrice: beforePrice,
          shipping: shipping,
          discountPrice: discountPrice,
          afterPrice: afterPrice,
          voucher: voucher,
        ),
      ),
    );
  }
}

final CartStateAsyncNotifierProvider =
    AsyncNotifierProvider.autoDispose<CartStateAsyncNotifier, CartState>(
      CartStateAsyncNotifier.new,
    );
